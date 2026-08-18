import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

// ─── Library geofence configuration ──────────────────────────────────────────
/// Koordinat pusat perpustakaan — ubah sesuai koordinat asli
const LatLng kLibraryCenter = LatLng(-7.748199247645015, 110.3552770854176);

/// Radius geofence dalam meter
const double kGeofenceRadius = 200.0;

/// Key untuk menyimpan status geofence terakhir agar tidak double-trigger
const String _kLastInsideKey = 'geofence_was_inside';

// ─── Data model ───────────────────────────────────────────────────────────────
class GeofenceAlert {
  final String idPeminjaman;
  final String judul;
  final bool isOverdue;
  final int daysLeft;
  final String title;
  final String message;

  const GeofenceAlert({
    required this.idPeminjaman,
    required this.judul,
    required this.isOverdue,
    required this.daysLeft,
    required this.title,
    required this.message,
  });

  factory GeofenceAlert.fromJson(Map<String, dynamic> j) => GeofenceAlert(
        idPeminjaman: j['id_peminjaman'] ?? '',
        judul: j['judul'] ?? '',
        isOverdue: j['isOverdue'] ?? false,
        daysLeft: j['daysLeft'] ?? 0,
        title: j['title'] ?? '',
        message: j['message'] ?? '',
      );
}

class GeofenceState {
  final bool isInsideZone;
  final double distanceMeters;
  final Position? position;
  final List<GeofenceAlert> alerts;
  final bool isLoading;
  final bool permissionDenied;
  final String statusMessage;

  const GeofenceState({
    this.isInsideZone = false,
    this.distanceMeters = double.infinity,
    this.position,
    this.alerts = const [],
    this.isLoading = true,
    this.permissionDenied = false,
    this.statusMessage = 'Mendeteksi lokasi…',
  });

  GeofenceState copyWith({
    bool? isInsideZone,
    double? distanceMeters,
    Position? position,
    List<GeofenceAlert>? alerts,
    bool? isLoading,
    bool? permissionDenied,
    String? statusMessage,
  }) =>
      GeofenceState(
        isInsideZone: isInsideZone ?? this.isInsideZone,
        distanceMeters: distanceMeters ?? this.distanceMeters,
        position: position ?? this.position,
        alerts: alerts ?? this.alerts,
        isLoading: isLoading ?? this.isLoading,
        permissionDenied: permissionDenied ?? this.permissionDenied,
        statusMessage: statusMessage ?? this.statusMessage,
      );
}

// ─── GeofenceService ──────────────────────────────────────────────────────────
/// Orchestrates all 4 layers:
///   1. LBS       — continuous GPS position stream via geolocator
///   2. Geofence  — haversine radius check against kLibraryCenter
///   3. Context   — calls /api/smart-reminder/trigger to inspect active borrowings
///   4. Event     — fires local push notification + saves SmartReminder to DB
class GeofenceService extends ChangeNotifier {
  // Singleton
  static final GeofenceService _instance = GeofenceService._internal();
  factory GeofenceService() => _instance;
  GeofenceService._internal();

  // ── State ──────────────────────────────────────────────────────────
  GeofenceState _state = const GeofenceState();
  GeofenceState get state => _state;

  StreamSubscription<Position>? _positionSub;
  bool _wasInside = false;
  bool _initialized = false;

  // ── Local notifications ────────────────────────────────────────────
  final _localNotif = FlutterLocalNotificationsPlugin();

  Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _localNotif.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  }

  Future<void> _showLocalNotification(String title, String body, {int id = 0}) async {
    if (kIsWeb) return; // local notifications don't work on web
    const androidDetails = AndroidNotificationDetails(
      'smartreminder_geofence',
      'Geofence Alerts',
      channelDescription: 'Notifikasi saat masuk area perpustakaan',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails();
    await _localNotif.show(
      id,
      title,
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }

  // ── Initialise ─────────────────────────────────────────────────────
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _initLocalNotifications();
    await _loadPersistedState();
    await _startTracking();
  }

  Future<void> _loadPersistedState() async {
    final prefs = await SharedPreferences.getInstance();
    _wasInside = prefs.getBool(_kLastInsideKey) ?? false;
  }

  Future<void> _persistState(bool inside) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLastInsideKey, inside);
  }

  // ── Layer 1: LBS — GPS tracking ────────────────────────────────────
  Future<void> _startTracking() async {
    // Permission
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      _update(_state.copyWith(
        isLoading: false,
        permissionDenied: true,
        statusMessage: 'Izin lokasi ditolak.',
      ));
      return;
    }

    const settings = LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10);
    _positionSub?.cancel();
    _positionSub = Geolocator.getPositionStream(locationSettings: settings)
        .listen(_onPosition, onError: (_) {});
  }

  Future<void> checkAndRetryTracking() async {
    _update(_state.copyWith(isLoading: true, permissionDenied: false, statusMessage: 'Meminta izin lokasi…'));
    LocationPermission perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      _update(_state.copyWith(
        isLoading: false,
        permissionDenied: true,
        statusMessage: 'Izin lokasi ditolak.',
      ));
    } else {
      await _startTracking();
    }
  }

  // ── Layer 2: Geofence — radius check ───────────────────────────────
  void _onPosition(Position pos) {
    final userLL = LatLng(pos.latitude, pos.longitude);
    final dist = _haversine(userLL, kLibraryCenter);
    final inside = dist <= kGeofenceRadius;

    final msg = inside
        ? 'Anda berada di dalam zona perpustakaan!'
        : 'Anda berada ${dist.toStringAsFixed(0)} m dari perpustakaan';

    _update(_state.copyWith(
      position: pos,
      isInsideZone: inside,
      distanceMeters: dist,
      isLoading: false,
      statusMessage: msg,
    ));

    // ── Layers 3 & 4: trigger only on ENTER transition ─────────────
    if (inside && !_wasInside) {
      _onEnterZone(pos);
    }
    _wasInside = inside;
    _persistState(inside);
  }

  // ── Layer 3 & 4: Context-aware + Event-driven ──────────────────────
  Future<void> _onEnterZone(Position pos) async {
    // Log raw geofence entry
    try {
      await ApiService.post('/geofence/log', {
        'event': 'ENTER',
        'latitude': pos.latitude,
        'longitude': pos.longitude,
      });
    } catch (_) {}

    // Call context-aware engine on the backend
    try {
      final resp = await ApiService.post('/smart-reminder/trigger', {
        'lokasi_terdeteksi': 'Perpustakaan Universitas Teknologi Yogyakarta',
        'latitude': pos.latitude,
        'longitude': pos.longitude,
      });

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final List rawAlerts = data['alerts'] ?? [];
        final alerts = rawAlerts.map((a) => GeofenceAlert.fromJson(a)).toList();

        _update(_state.copyWith(alerts: alerts));

        // ── Layer 4: Event-driven local push notifications ─────────
        for (int i = 0; i < alerts.length; i++) {
          await _showLocalNotification(alerts[i].title, alerts[i].message, id: i);
        }

        // Generic entry notification if no specific alert
        if (alerts.isEmpty) {
          await _showLocalNotification(
            'Anda di Perpustakaan',
            'Selamat datang! Cek buku yang perlu dikembalikan.',
          );
        }
      }
    } catch (_) {
      // Show generic entry notification even if API call fails
      await _showLocalNotification(
        'Anda di Perpustakaan',
        'Selamat datang di area perpustakaan!',
      );
    }
  }

  void _update(GeofenceState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }

  // ── Haversine distance (meters) ────────────────────────────────────
  double _haversine(LatLng a, LatLng b) {
    const r = 6371000.0;
    final dLat = _rad(b.latitude - a.latitude);
    final dLon = _rad(b.longitude - a.longitude);
    final x = sin(dLat / 2) * sin(dLat / 2) +
        cos(_rad(a.latitude)) * cos(_rad(b.latitude)) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(x), sqrt(1 - x));
  }

  double _rad(double d) => d * pi / 180;
}
