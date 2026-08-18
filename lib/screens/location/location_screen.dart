import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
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

  // ─── Dynamic Open Status Helper ────────────────────────────────────
  bool _isLibraryOpen() {
    final now = DateTime.now();
    final day = now.weekday; // 1 = Monday, ..., 7 = Sunday
    final hour = now.hour;
    final minute = now.minute;
    final currentMinutes = hour * 60 + minute;

    if (day >= 1 && day <= 5) {
      // Senin - Jumat: 08.00 - 18.00 WIB
      return currentMinutes >= 8 * 60 && currentMinutes < 18 * 60;
    } else if (day == 6) {
      // Sabtu: 09.00 - 15.00 WIB
      return currentMinutes >= 9 * 60 && currentMinutes < 15 * 60;
    } else {
      // Minggu & Hari Libur: Tutup
      return false;
    }
  }

  String _getLibraryStatusMessage() {
    final isOpen = _isLibraryOpen();
    if (isOpen) {
      final now = DateTime.now();
      final isSaturday = now.weekday == 6;
      final closeTime = isSaturday ? '15.00' : '18.00';
      return 'Buka Sekarang (Tutup pukul $closeTime WIB)';
    } else {
      final now = DateTime.now();
      final day = now.weekday;
      String nextOpen = 'Besok pukul 08.00 WIB';
      if (day == 5) { // Friday
        nextOpen = 'Sabtu pukul 09.00 WIB';
      } else if (day == 6 || day == 7) { // Saturday or Sunday
        nextOpen = 'Senin pukul 08.00 WIB';
      }
      return 'Tutup Sekarang (Buka kembali $nextOpen)';
    }
  }

  Widget _buildCurvedHeader(BuildContext context, GeofenceState s) {
    final top = MediaQuery.of(context).padding.top;
    return Padding(
      padding: EdgeInsets.only(top: top + 10, bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A2B5E), // Navy blue
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Jadwal & Lokasi',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            if (s.alerts.isNotEmpty)
              Stack(
                alignment: Alignment.topRight,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 22),
                    onPressed: () => _showAlertsSheet(context, s.alerts),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${s.alerts.length}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 450.ms).slideY(begin: -0.05);
  }

  // ─── Build ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final s = _service.state;
    final isOpen = _isLibraryOpen();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB), // Consistent background grey
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Curved Header ────────────────────────────────────────────
            _buildCurvedHeader(context, s),
            const SizedBox(height: 12),

            // ── Dynamic Open Status Banner ──────────────────────────────
            _buildOpenStatusBanner(isOpen),
            const SizedBox(height: 16),

            // ── Jam Operasional Card ─────────────────────────────────────
            _buildOpenHoursCard(),
            const SizedBox(height: 16),

            // ── Informasi Lokasi & Kontak Card ───────────────────────────
            _buildInfoCard(),
            const SizedBox(height: 16),

            // ── Fitur Geofencing & Smart Reminder Section ────────────────
            _buildGeofencingSection(s),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOpenStatusBanner(bool isOpen) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isOpen 
              ? [const Color(0xFF10B981), const Color(0xFF059669)] // Green gradient
              : [const Color(0xFF9BA4BE), const Color(0xFF6B7280)], // Grey gradient
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isOpen ? const Color(0xFF10B981) : const Color(0xFF6B7280))
                .withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isOpen ? Icons.check_circle_rounded : Icons.lock_clock_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOpen ? 'PERPUSTAKAAN BUKA' : 'PERPUSTAKAAN TUTUP',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _getLibraryStatusMessage(),
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05);
  }

  // ─── Jam Operasional Card ──────────────────────────────────────────
  Widget _buildOpenHoursCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E5F2), width: 1.2),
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
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.alarm_rounded, color: Color(0xFF1A2B5E), size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Jam Operasional',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0E1B40),
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFECF0F8), thickness: 1.2),
          _hoursRow('Senin – Jumat', '08.00 – 18.00 WIB', 1),
          const SizedBox(height: 8),
          _hoursRow('Sabtu', '09.00 – 15.00 WIB', 6),
          const SizedBox(height: 8),
          _hoursRow('Minggu & Hari Libur', 'Tutup', 7, isClosed: true),
        ],
      ),
    ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.05);
  }

  Widget _hoursRow(String day, String hours, int weekdayIndex, {bool isClosed = false}) {
    final currentDay = DateTime.now().weekday;
    final isToday = (weekdayIndex == 1 && currentDay >= 1 && currentDay <= 5) ||
                    (weekdayIndex == 6 && currentDay == 6) ||
                    (weekdayIndex == 7 && currentDay == 7);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isToday ? const Color(0xFFEFF6FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday ? const Color(0xFFBFDBFE) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (isToday) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                day,
                style: GoogleFonts.poppins(
                  fontSize: 13.5, 
                  color: isToday ? const Color(0xFF1E40AF) : const Color(0xFF4A5679),
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                hours,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w700,
                  color: isClosed ? AppColors.error : (isToday ? const Color(0xFF1E40AF) : const Color(0xFF1A2B5E)),
                ),
              ),
              if (isToday) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Hari Ini',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E40AF),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ─── Informasi Kontak & Lokasi ─────────────────────────────────────
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E5F2), width: 1.2),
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
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.info_outline_rounded, color: Color(0xFF1A2B5E), size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Lokasi & Kontak',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0E1B40),
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFECF0F8), thickness: 1.2),
          _infoRow(Icons.pin_drop_rounded, 'Alamat Perpustakaan',
              'Jl. Ring Road Utara No. 81, Mlati, Sleman, Yogyakarta'),
          const Divider(height: 20, color: Color(0xFFECF0F8)),
          _infoRow(Icons.phone_rounded, 'Nomor Telepon', '+62 21-555-1234'),
          const Divider(height: 20, color: Color(0xFFECF0F8)),
          _infoRow(Icons.email_rounded, 'Email Resmi', 'perpus.kota@smartreminder.id'),
        ],
      ),
    ).animate(delay: 150.ms).fadeIn(duration: 400.ms).slideY(begin: 0.05);
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6FB),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF1A2B5E), size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFF9BA4BE),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  color: const Color(0xFF4A5679),
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Fitur Geofencing & Smart Reminder ─────────────────────────────
  Widget _buildGeofencingSection(GeofenceState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE0E5F2), width: 1.2),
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
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.radar_rounded, color: Color(0xFF1A2B5E), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Layanan Geofencing',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0E1B40),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24, color: Color(0xFFECF0F8), thickness: 1.2),

              // Deskripsi Singkat
              Text(
                'Aktifkan pengingat cerdas otomatis ketika Anda tiba di area perpustakaan.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFF4A5679),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),

              // Status Chips (Flat indicators, non-clickable)
              _buildStatusChips(s),
              const SizedBox(height: 16),

              if (s.permissionDenied)
                _buildInlinePermissionDenied()
              else ...[
                _buildMap(s),
                const SizedBox(height: 14),
                _buildStatusCard(s),
                if (s.alerts.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _buildContextAlertCard(s),
                ],
              ],
            ],
          ),
        ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.05),
      ],
    );
  }

  Widget _buildStatusChips(GeofenceState s) {
    final gpsActive = !s.isLoading && !s.permissionDenied;
    final inside = s.isInsideZone;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // GPS Status Chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: gpsActive ? const Color(0xFFECFDF5) : const Color(0xFFFFECEB),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: gpsActive ? const Color(0xFFA7F3D0) : const Color(0xFFFCA5A5),
              width: 1.1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                gpsActive ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
                color: gpsActive ? AppColors.success : AppColors.error,
                size: 13,
              ),
              const SizedBox(width: 5),
              Text(
                gpsActive ? 'GPS: Aktif' : 'GPS: Mati',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: gpsActive ? AppColors.success : AppColors.error,
                ),
              ),
            ],
          ),
        ),
        // Location Zone Status Chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: inside ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF), // Soft green or soft blue
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: inside ? const Color(0xFFA7F3D0) : const Color(0xFFBFDBFE),
              width: 1.1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on_rounded,
                color: inside ? AppColors.success : const Color(0xFF2563EB), // Green or blue icon
                size: 13,
              ),
              const SizedBox(width: 5),
              Text(
                inside ? 'Di Area Perpus' : 'Di Luar Area',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: inside ? AppColors.success : const Color(0xFF2563EB), // Green or blue text
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInlinePermissionDenied() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFECEB), // Soft red/pink
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFCA5A5), width: 1),
      ),
      child: Column(
        children: [
          const Icon(Icons.location_off_rounded, color: AppColors.error, size: 36),
          const SizedBox(height: 10),
          Text(
            'Izin Lokasi Nonaktif',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF991B1B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pengingat berbasis lokasi (geofencing) tidak aktif karena izin lokasi ditolak.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF7F1D1D),
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () => _service.checkAndRetryTracking(),
              child: Text(
                'Aktifkan Izin Lokasi',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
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
      height: 200,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECF0F8), width: 1.5),
      ),
      child: FlutterMap(
        mapController: _mapController,
        options: const MapOptions(
          initialCenter: kLibraryCenter,
          initialZoom: 15,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
                        : const Color(0xFF1A2B5E))
                    .withValues(alpha: 0.12),
                borderColor: s.isInsideZone
                    ? AppColors.success
                    : const Color(0xFF1A2B5E),
                borderStrokeWidth: 1.8,
              ),
            ],
          ),
          MarkerLayer(
            markers: [
              // Library marker
              Marker(
                point: kLibraryCenter,
                width: 40,
                height: 40,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A2B5E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.local_library_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
              // User position marker
              if (userLL != null)
                Marker(
                  point: userLL,
                  width: 36,
                  height: 36,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, child) => Transform.scale(
                      scale: 0.85 + _pulseController.value * 0.15,
                      child: child,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: s.isInsideZone ? AppColors.success : AppColors.accentPink,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: (s.isInsideZone ? AppColors.success : AppColors.accentPink)
                                .withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 1.5,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.my_location_rounded,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Status card ───────────────────────────────────────────────────
  Widget _buildStatusCard(GeofenceState s) {
    final color = s.isInsideZone ? AppColors.success : const Color(0xFF1A2B5E);
    final bgColor = s.isInsideZone ? const Color(0xFFECFDF5) : const Color(0xFFF4F6FB);
    final borderColor = s.isInsideZone ? const Color(0xFFA7F3D0) : const Color(0xFFECF0F8);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          s.isLoading
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: color))
              : Icon(
                  s.isInsideZone
                      ? Icons.check_circle_rounded
                      : Icons.location_searching_rounded,
                  color: color,
                  size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              s.statusMessage,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Context-aware alert card ─────────────────────────────────────
  Widget _buildContextAlertCard(GeofenceState s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: AppColors.error, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Reminder Aktif',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Terdeteksi di area perpustakaan',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5, 
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFECF0F8)),
          ...s.alerts.map((a) => _buildAlertItem(a)),
        ],
      ),
    );
  }

  Widget _buildAlertItem(GeofenceAlert alert) {
    final color = alert.isOverdue ? AppColors.error : AppColors.warning;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 3.5,
            height: 42,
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
                Text(
                  alert.title,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  alert.message,
                  style: GoogleFonts.poppins(
                    fontSize: 11, 
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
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
            Text(
              'Smart Reminder',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ...alerts.map((a) => _buildAlertItem(a)),
          ],
        ),
      ),
    );
  }
}
