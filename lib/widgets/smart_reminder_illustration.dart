import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SmartReminderIllustration extends StatelessWidget {
  final double size;

  const SmartReminderIllustration({super.key, this.size = 200});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Outer soft glowing background circle
          Container(
            width: size * 0.9,
            height: size * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF2E4080).withValues(alpha: 0.25),
                  const Color(0xFF1D2C5E).withValues(alpha: 0.0),
                ],
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
           .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.05, 1.05), duration: 2500.ms, curve: Curves.easeInOut),

          // 2. Decorative floating circle (small)
          Positioned(
            top: size * 0.15,
            right: size * 0.15,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF8E99F3), Color(0xFF5C6BC0)],
                ),
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
           .move(begin: const Offset(0, 0), end: const Offset(-5, 8), duration: 2000.ms, curve: Curves.easeInOut),

          // 3. Decorative floating circle (smaller)
          Positioned(
            bottom: size * 0.2,
            left: size * 0.1,
            child: Container(
              width: size * 0.08,
              height: size * 0.08,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF2E4080),
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
           .move(begin: const Offset(0, 0), end: const Offset(6, -6), duration: 1800.ms, curve: Curves.easeInOut),

          // 4. Main Stacked Book & Clock Illustration
          Stack(
            alignment: Alignment.center,
            children: [
              // The Open Book backing shape
              Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002)
                  ..rotateX(-0.1)
                  ..rotateY(0.2)
                  ..rotateZ(-0.05),
                alignment: FractionalOffset.center,
                child: Container(
                  width: size * 0.55,
                  height: size * 0.45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFF2E4080).withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Stylized lines in the book
                        Container(width: size * 0.35, height: 5, decoration: BoxDecoration(color: const Color(0xFF2E4080).withValues(alpha: 0.7), borderRadius: BorderRadius.circular(4))),
                        Container(width: size * 0.3, height: 5, decoration: BoxDecoration(color: const Color(0xFF2E4080).withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4))),
                        Container(width: size * 0.38, height: 5, decoration: BoxDecoration(color: const Color(0xFF2E4080).withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4))),
                        Container(width: size * 0.2, height: 5, decoration: BoxDecoration(color: const Color(0xFF8E99F3).withValues(alpha: 0.6), borderRadius: BorderRadius.circular(4))),
                      ],
                    ),
                  ),
                ),
              ).animate()
               .slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOutCubic)
               .fadeIn(duration: 600.ms),

              // The Smart Alarm/Bell intersecting
              Positioned(
                bottom: -size * 0.05,
                right: -size * 0.05,
                child: Container(
                  width: size * 0.35,
                  height: size * 0.35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5C6BC0), Color(0xFF1A2B5E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1A2B5E).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(4, 4),
                      ),
                    ],
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.alarm_on_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ).animate()
                 .scale(begin: const Offset(0.3, 0.3), duration: 700.ms, delay: 200.ms, curve: Curves.elasticOut),
              ),

              // Small geofence-map pin icon indicator
              Positioned(
                top: -size * 0.06,
                left: -size * 0.04,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53935),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE53935).withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ).animate()
                 .scale(begin: const Offset(0.3, 0.3), duration: 700.ms, delay: 400.ms, curve: Curves.elasticOut),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
