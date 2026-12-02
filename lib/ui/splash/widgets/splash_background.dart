import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

/// Soft radial brand background with subtle concentric ecosystem orbits.
class SplashBackground extends StatelessWidget {
  const SplashBackground({
    required this.orbitOpacity,
    required this.glow,
    required this.rotation,
    super.key,
  });

  final double orbitOpacity;
  final double glow;
  final double rotation;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.15,
              colors: [AppColors.white, Color(0xFFF8FBFE), Color(0xFFEAF1F8)],
              stops: [0, 0.55, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 0.6,
              colors: [
                AppColors.brandRed.withValues(alpha: 0.10 * glow),
                AppColors.brandRed.withValues(alpha: 0.03 * glow),
                AppColors.brandRed.withValues(alpha: 0),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
        if (orbitOpacity > 0.001)
          IgnorePointer(
            child: Transform.rotate(
              angle: rotation,
              child: CustomPaint(painter: _OrbitPainter(opacity: orbitOpacity)),
            ),
          ),
      ],
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({required this.opacity});

  final double opacity;

  static const _rings = <double>[0.23, 0.35, 0.47, 0.61];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final shortestSide = math.min(size.width, size.height);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..isAntiAlias = true;

    for (var index = 0; index < _rings.length; index++) {
      final radius = shortestSide * _rings[index];
      final isBrandRing = index.isEven;
      stroke.color = (isBrandRing ? AppColors.brandRed : AppColors.inkMuted)
          .withValues(alpha: opacity * (index == 0 ? 0.16 : 0.085));
      canvas.drawCircle(center, radius, stroke);

      final nodePaint = Paint()
        ..style = PaintingStyle.fill
        ..isAntiAlias = true
        ..color = AppColors.brandRed.withValues(
          alpha: opacity * (index == 0 ? 0.22 : 0.12),
        );
      final nodeAngle = index * 1.35;
      final nodeOffset = Offset(
        center.dx + math.cos(nodeAngle) * radius,
        center.dy + math.sin(nodeAngle) * radius,
      );
      canvas.drawCircle(nodeOffset, index == 0 ? 2.4 : 1.7, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) {
    return oldDelegate.opacity != opacity;
  }
}
