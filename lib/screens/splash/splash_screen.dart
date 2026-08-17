import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startTransition();
  }

  Future<void> _startTransition() async {
    // Hold splash screen for 2.5 seconds for branding and illustration appreciation
    await Future.delayed(const Duration(milliseconds: 2500));
    
    if (!mounted) return;

    // Check if token exists to auto-login
    final token = await ApiService.getToken();
    
    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    const navyDark = Color(0xFF070F2B);
    const white = Color(0xFFFFFFFF);

    return Scaffold(
      backgroundColor: navyDark,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/smart_reminder_logo.png',
                    width: 150,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
              ).animate().scale(begin: const Offset(0.7, 0.7), duration: 800.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 32),
              
              // App Name
              Text(
                'SmartReminder',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ).animate().fadeIn(duration: 600.ms, curve: Curves.easeOut)
                       .slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOutCubic),
              
              const SizedBox(height: 6),
              
              // App Subtitle
              Text(
                'Sistem Pengingat & Layanan Perpustakaan Cerdas',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: white.withValues(alpha: 0.65),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(duration: 800.ms, delay: 200.ms),
              
              const SizedBox(height: 48),
              
              // Premium Pulsing Circular Progress Indicator
              SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8E99F3)),
                  backgroundColor: white.withValues(alpha: 0.1),
                ),
              ).animate(onPlay: (controller) => controller.repeat())
               .shimmer(duration: 1800.ms, color: Colors.white30),
            ],
          ),
        ),
      ),
    );
  }
}
