import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../data/splash_products.dart';

/// A compact product tile with its full label beneath the icon.
///
/// All animation values are supplied by [SplashScreen] so this widget stays a
/// cheap, presentation-only leaf that only repaints its own transform.
class FloatingProductCard extends StatelessWidget {
  const FloatingProductCard({
    required this.product,
    required this.width,
    required this.opacity,
    required this.scale,
    required this.offsetY,
    required this.rotation,
    required this.blurSigma,
    required this.showSubtitle,
    super.key,
  });

  final SplashProduct product;
  final double width;
  final double opacity;
  final double scale;
  final double offsetY;
  final double rotation;
  final double blurSigma;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final radius = width * 0.16;
    final iconSize = (width * 0.30).clamp(28.0, 46.0);
    final titleSize = (width * 0.10).clamp(11.0, 14.0);
    final subtitleSize = (width * 0.078).clamp(8.0, 10.5);

    Widget card = Container(
      width: width,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.095,
        vertical: width * 0.075,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.white.withValues(alpha: 0.96),
            Color.alphaBlend(
              product.background.withValues(alpha: 0.82),
              AppColors.white,
            ),
          ],
        ),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.85),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: product.foreground.withValues(alpha: 0.16),
            blurRadius: width * 0.16,
            offset: Offset(0, width * 0.06),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: product.background,
              shape: BoxShape.circle,
              border: Border.all(
                color: product.foreground.withValues(alpha: 0.18),
              ),
            ),
            child: Icon(
              product.icon,
              size: iconSize * 0.56,
              color: product.foreground,
            ),
          )),
          SizedBox(height: width * 0.075),
          SizedBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  product.title,
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
                    height: 1.12,
                    letterSpacing: -0.1,
                  ),
                ),
                if (showSubtitle) ...[
                  const SizedBox(height: 2),
                  Text(
                    product.subtitle,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: TextStyle(
                      color: AppColors.inkMuted,
                      fontSize: subtitleSize,
                      fontWeight: FontWeight.w500,
                      height: 1.1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    card = RepaintBoundary(child: card);

    if (blurSigma > 0.05) {
      card = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: blurSigma,
          sigmaY: blurSigma,
          tileMode: TileMode.decal,
        ),
        child: card,
      );
    }

    return Semantics(
      label: product.title,
      container: true,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, offsetY),
          child: Transform.rotate(
            angle: rotation,
            child: Transform.scale(scale: scale, child: card),
          ),
        ),
      ),
    );
  }
}
