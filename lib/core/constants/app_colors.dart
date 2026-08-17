import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary
  static const Color primaryBlue = Color(0xFF1A237E);
  static const Color primaryPurple = Color(0xFF7B1FA2);

  // Accent
  static const Color accentPink = Color(0xFFE91E8C);
  static const Color accentPinkLight = Color(0xFFF48FB1);

  // Background
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundGray = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFECEFF1);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, primaryPurple],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, accentPink],
  );

  static const LinearGradient heroBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A237E), Color(0xFF7B1FA2), Color(0xFFE91E8C)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF283593), Color(0xFF6A1B9A)],
  );

  // Glassmorphism
  static const Color glassWhite = Color(0x26FFFFFF);
  static const Color glassBorder = Color(0x40FFFFFF);

  // Shadows
  static List<BoxShadow> primaryShadow = [
    BoxShadow(
      color: primaryBlue.withValues(alpha: 0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> pinkShadow = [
    BoxShadow(
      color: accentPink.withValues(alpha: 0.35),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  // Warm Brown theme colors for reference design
  static const Color warmBrownDark = Color(0xFF6D4C41);
  static const Color warmBrownLight = Color(0xFFD7CCC8);
  static const Color warmBrownMedium = Color(0xFF8D6E63);
  static const Color warmBrownAccent = Color(0xFF5D4037);
  static const Color warmBg = Color(0xFFFBE9E7);
  static const Color warmSurface = Color(0xFFEFEBE9);
  static const Color warmBannerBg = Color(0xFFF7ECE1);

}
