import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/splash_config.dart';

class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key, required this.glow});
  final double glow;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: SplashConfig.warmWhite),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.12),
            radius: 0.7,
            colors: [
              Color.lerp(
                SplashConfig.warmWhite,
                const Color(0xFFFFE6E8),
                glow,
              )!,
              const Color(0xFFFFF8F8),
              Colors.white,
            ],
            stops: const [0, 0.53, 1],
          ),
        ),
      ),
      IgnorePointer(child: CustomPaint(painter: _DotPainter())),
    ],
  );
}

class _DotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .45);
    final extent = math.max(size.width, size.height) * .55;
    final paint = Paint()..isAntiAlias = true;
    for (double y = 8; y < size.height; y += 17) {
      for (double x = 8; x < size.width; x += 17) {
        final falloff = (1 - (Offset(x, y) - center).distance / extent).clamp(
          0.0,
          1.0,
        );
        if (falloff < .05) continue;
        paint.color = SplashConfig.red.withValues(alpha: .065 * falloff);
        canvas.drawCircle(Offset(x, y), .7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class OrbitalRings extends StatelessWidget {
  const OrbitalRings({
    super.key,
    required this.radius,
    required this.progress,
    required this.rotation,
  });
  final double radius;
  final double progress;
  final double rotation;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: radius * 2 + 12,
    child: CustomPaint(
      painter: _RingPainter(
        radius: radius,
        progress: progress,
        rotation: rotation,
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.radius,
    required this.progress,
    required this.rotation,
  });
  final double radius, progress, rotation;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = Paint()
      ..color = SplashConfig.red.withValues(alpha: .12 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9
      ..isAntiAlias = true;
    final inner = Paint()
      ..color = SplashConfig.red.withValues(alpha: .10 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..isAntiAlias = true;
    final expansion = .65 + .35 * progress;
    canvas.drawCircle(center, radius * expansion, outer);
    final r = radius * .75 * expansion;
    for (var i = 0; i < 36; i++) {
      final start = rotation + i * math.pi * 2 / 36;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        start,
        math.pi / 54,
        false,
        inner,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      radius != old.radius ||
      progress != old.progress ||
      rotation != old.rotation;
}
