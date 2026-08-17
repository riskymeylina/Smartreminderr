import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/geofence_service.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  late AnimationController _pulseController;
  late final GeofenceService _service;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _service = GeofenceService();
    _service.init();
    _service.addListener(_onServiceUpdate);
  }

  void _onServiceUpdate() {
    if (!mounted) return;
    setState(() {});
    // Animate map to new user position
    final pos = _service.state.position;
    if (pos != null) {
      try {
        _mapController.move(
          LatLng(pos.latitude, pos.longitude),
          16,
        );
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _service.removeListener(_onServiceUpdate);
    _pulseController.dispose();
    super.dispose();
  }

  // ─── Build ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final s = _service.state;
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      appBar: AppBar(
        title: const Text('Lokasi & Geofencing'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_rounded),
        ),
        actions: [
          if (s.alerts.isNotEmpty)
            Stack(
              alignment: Alignment.topRight,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_active_rounded),
                  onPressed: () => _showAlertsSheet(context, s.alerts),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${s.alerts.length}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildLayerBadges(),
            const SizedBox(height: 14),
            _buildMap(s),
            const SizedBox(height: 14),
            _buildStatusCard(s),
            if (s.alerts.isNotEmpty) ...[
              const SizedBox(height: 14),
              _buildContextAlertCard(s),
            ],
            const SizedBox(height: 14),
            _buildInfoCard(),
            const SizedBox(height: 14),
            _buildOpenHoursCard(),
          ],
        ),
      ),
    );
  }

  // ─── Layer badges ──────────────────────────────────────────────────
  Widget _buildLayerBadges() {
    final s = _service.state;
    return Row(
      children: [
        _badge('LBS', Icons.gps_fixed_rounded,
            active: !s.isLoading && !s.permissionDenied),
        const SizedBox(width: 8),
        _badge('Geofence', Icons.radar_rounded, active: s.isInsideZone),
        const SizedBox(width: 8),
        _badge('Context', Icons.psychology_rounded, active: s.alerts.isNotEmpty),
        const SizedBox(width: 8),
        _badge('Event', Icons.notifications_rounded, active: s.alerts.isNotEmpty),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _badge(String label, IconData icon, {bool active = false}) {
    final color = active ? AppColors.success : AppColors.textSecondary;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.success.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: active
                  ? AppColors.success.withValues(alpha: 0.4)
                  : AppColors.backgroundGray),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: color)),
          ],
        ),
      ),
    );
  }

  // ─── Map ───────────────────────────────────────────────────────────
  Widget _buildMap(GeofenceState s) {
    final userPos = s.position;
    final userLL = userPos != null
        ? LatLng(userPos.latitude, userPos.longitude)
        : null;

    return Container(
      height: 280,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.primaryShadow,
      ),
      child: s.permissionDenied
          ? _buildPermissionDenied()
          : FlutterMap(
              mapController: _mapController,
              options: const MapOptions(
                initialCenter: kLibraryCenter,
                initialZoom: 15,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.smartreminder.app',
                ),
                // Geofence zone circle
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: kLibraryCenter,
                      radius: kGeofenceRadius,
                      useRadiusInMeter: true,
                      color: (s.isInsideZone
                              ? AppColors.success
                              : AppColors.primaryPurple)
                          .withValues(alpha: 0.15),
                      borderColor: s.isInsideZone
                          ? AppColors.success
                          : AppColors.primaryPurple,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    // Library marker
                    Marker(
                      point: kLibraryCenter,
                      width: 48,
                      height: 48,
                      child: _buildLibraryMarker(),
                    ),
                    // User position marker
                    if (userLL != null)
                      Marker(
                        point: userLL,
                        width: 44,
                        height: 44,
                        child: _buildUserMarker(s.isInsideZone),
                      ),
                  ],
                ),
              ],
            ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15);
  }

  Widget _buildPermissionDenied() {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.primaryGradient),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off_rounded, color: Colors.white, size: 48),
            SizedBox(height: 12),
            Text('Izin Lokasi Ditolak',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('Aktifkan izin lokasi di pengaturan perangkat Anda.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildLibraryMarker() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        shape: BoxShape.circle,
        boxShadow: AppColors.primaryShadow,
      ),
      child: const Icon(Icons.local_library_rounded,
          color: Colors.white, size: 26),
    );
  }

  Widget _buildUserMarker(bool inside) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (_, child) =>
          Transform.scale(scale: 0.85 + _pulseController.value * 0.15, child: child),
      child: Container(
        decoration: BoxDecoration(
          color: inside ? AppColors.success : AppColors.accentPink,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: (inside ? AppColors.success : AppColors.accentPink)
                  .withValues(alpha: 0.5),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const Icon(Icons.my_location_rounded,
            color: Colors.white, size: 22),
      ),
    );
  }

  // ─── Status card ───────────────────────────────────────────────────
  Widget _buildStatusCard(GeofenceState s) {
    final color = s.isInsideZone ? AppColors.success : AppColors.primaryPurple;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          s.isLoading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: color))
              : Icon(
                  s.isInsideZone
                      ? Icons.check_circle_rounded
                      : Icons.location_searching_rounded,
                  color: color,
                  size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              s.statusMessage,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color),
            ),
          ),
        ],
      ),
    ).animate(delay: 100.ms).fadeIn(duration: 350.ms);
  }

  // ─── Context-aware alert card ─────────────────────────────────────
  Widget _buildContextAlertCard(GeofenceState s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: AppColors.error, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Smart Reminder Aktif',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                    Text('Terdeteksi lokasi perpustakaan',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          ...s.alerts.map((a) => _buildAlertItem(a)),
        ],
      ),
    ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.1);
  }

  Widget _buildAlertItem(GeofenceAlert alert) {
    final color = alert.isOverdue ? AppColors.error : AppColors.warning;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: color)),
                const SizedBox(height: 2),
                Text(alert.message,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAlertsSheet(BuildContext ctx, List<GeofenceAlert> alerts) {
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Smart Reminder',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            ...alerts.map((a) => _buildAlertItem(a)),
          ],
        ),
      ),
    );
  }

  // ─── Info & hours cards ────────────────────────────────────────────
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Informasi Kontak',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          _infoRow(Icons.pin_drop_rounded,
              'Jl. Ring Road Utara No. 81, Mlati, Sleman, Yogyakarta'),
          const Divider(height: 24),
          _infoRow(Icons.phone_rounded, '+62 21-555-1234'),
          const Divider(height: 24),
          _infoRow(Icons.email_rounded, 'perpus.kota@smartreminder.id'),
        ],
      ),
    ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildOpenHoursCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Jam Operasional',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          _hoursRow('Senin – Jumat', '08.00 – 18.00 WIB'),
          const SizedBox(height: 10),
          _hoursRow('Sabtu', '09.00 – 15.00 WIB'),
          const SizedBox(height: 10),
          _hoursRow('Minggu & Hari Libur', 'Tutup', isClosed: true),
        ],
      ),
    ).animate(delay: 250.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _infoRow(IconData icon, String detail) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryPurple, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(detail,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.4)),
        ),
      ],
    );
  }

  Widget _hoursRow(String day, String hours, {bool isClosed = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(day,
            style:
                const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        Text(hours,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color:
                    isClosed ? AppColors.error : AppColors.primaryBlue)),
      ],
    );
  }
}
