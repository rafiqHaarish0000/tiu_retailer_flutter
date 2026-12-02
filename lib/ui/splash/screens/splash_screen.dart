import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../theme/app_colors.dart';
import '../../auth/screens/login_screen.dart';
import '../../onboarding/screens/onboarding_screen.dart';
import '../data/splash_products.dart';
import '../widgets/floating_product_card.dart';
import '../widgets/splash_background.dart';

/// Premium animated splash screen for the Top it Up retailer super app.
///
/// The animation is driven by a single [AnimationController] so every phase
/// stays perfectly in sync. Cards stagger in, float while the brand is revealed,
/// and then make way for a clean, focused brand lockup before navigation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const Duration animationDuration = Duration(milliseconds: 5500);
  static const Duration reducedMotionDuration = Duration(milliseconds: 1200);
  static const Duration navigationTransition = Duration(milliseconds: 620);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const double _cardEntranceStart = 0.067;
  static const double _cardEntranceStagger = 0.043;
  static const double _cardEntranceLength = 0.20;
  static const double _cardsFadeStart = 0.733;
  static const double _cardsFadeEnd = 0.90;
  static const double _brandRevealStart = 0.233;
  static const double _brandRevealEnd = 0.60;
  static const double _taglineRevealStart = 0.40;
  static const double _taglineRevealEnd = 0.68;

  late final AnimationController _controller;
  late final bool _reduceMotion;
  bool _navigated = false;
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    _reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    _controller = AnimationController(
      vsync: this,
      animationBehavior: AnimationBehavior.preserve,
      duration: _reduceMotion
          ? SplashScreen.reducedMotionDuration
          : SplashScreen.animationDuration,
    );
    _run();
  }

  Future<void> _run() async {
    await Future.wait<void>([_controller.forward(), _initializeApp()]);
    if (!mounted) return;
    _navigateToNextScreen();
  }

  /// Placeholder for the real startup/auth bootstrap.
  ///
  /// The app currently has no session restoration or authentication call, so
  /// the existing destination remains [LoginScreen].
  Future<void> _initializeApp() async {
    final prefs = await SharedPreferences.getInstance();
    _showOnboarding = !(prefs.getBool('onboarding_seen') ?? false);
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  void _navigateToNextScreen() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: SplashScreen.navigationTransition,
        pageBuilder: (_, _, _) => _showOnboarding
            ? const OnboardingScreen()
            : const LoginScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.015, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFE),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final orbitAppear = _easeOutCubic(_segment(t, 0, 0.10));
          final orbitFade = _easeInOutCubic(
            _segment(t, _cardsFadeStart, _cardsFadeEnd),
          );
          final orbitOpacity = orbitAppear * (1 - 0.85 * orbitFade);
          final glow =
              _easeOutCubic(_segment(t, 0, 0.12)) *
              (0.78 + 0.22 * math.sin(t * math.pi * 2));
          final rotation = _reduceMotion ? 0.0 : t * math.pi * 0.35;

          return Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: SplashBackground(
                  orbitOpacity: orbitOpacity,
                  glow: glow.clamp(0.0, 1.0),
                  rotation: rotation,
                ),
              ),
              SafeArea(
                minimum: const EdgeInsets.all(8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    return Stack(
                      fit: StackFit.expand,
                      clipBehavior: Clip.hardEdge,
                      children: [
                        ..._buildProductCards(t, size),
                        _buildBranding(t, size),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildProductCards(double t, Size size) {
    final shortestSide = math.min(size.width, size.height);
    final baseWidth = (shortestSide * 0.33).clamp(108.0, 176.0);
    final fadeOut = _easeInOutCubic(
      _segment(t, _cardsFadeStart, _cardsFadeEnd),
    );

    return List<Widget>.generate(splashProducts.length, (index) {
      final product = splashProducts[index];
      final entranceBegin = _cardEntranceStart + index * _cardEntranceStagger;
      final entranceEnd = entranceBegin + _cardEntranceLength;
      final entrance = _easeOutCubic(_segment(t, entranceBegin, entranceEnd));
      final cardWidth = baseWidth;

      final floatPhase = index * 1.9;
      final breathPhase = index * 1.35;
      final floatOffset =
          math.sin(t * math.pi * 2 * 1.6 + floatPhase) * 7 * entrance;
      final breathDepth = index.isEven ? 0.025 : 0.055;
      final breathOpacity =
          1 -
          breathDepth *
              (0.5 + 0.5 * math.sin(t * math.pi * 2 * 1.15 + breathPhase));
      final breathScale =
          1 + 0.012 * math.sin(t * math.pi * 2 * 0.9 + breathPhase);

      final opacity =
          entrance * (1 - fadeOut) * (_reduceMotion ? 1 : breathOpacity);
      final scale = _reduceMotion
          ? 1.0
          : (0.75 + 0.25 * entrance) * (1 - 0.10 * fadeOut) * breathScale;
      final offsetY = _reduceMotion ? 0.0 : (1 - entrance) * 26 + floatOffset;
      final rotation = _reduceMotion
          ? 0.0
          : product.tiltDegrees * (math.pi / 180) * (1 - entrance);
      final blurSigma = _reduceMotion ? 0.0 : (1 - entrance) * 3.2;

      final placement = _placementFor(product.slot, size);

      return Positioned(
        left: placement.left,
        top: placement.top,
        right: placement.right,
        bottom: placement.bottom,
        child: FloatingProductCard(
          key: ValueKey<String>(product.title),
          product: product,
          width: cardWidth,
          opacity: opacity,
          scale: scale,
          offsetY: offsetY,
          rotation: rotation,
          blurSigma: blurSigma,
          showSubtitle: cardWidth >= 150,
        ),
      );
    });
  }

  Widget _buildBranding(double t, Size size) {
    final logoProgress = _easeOutCubic(
      _segment(t, _brandRevealStart, _brandRevealEnd),
    );
    final taglineProgress = _easeOutCubic(
      _segment(t, _taglineRevealStart, _taglineRevealEnd),
    );
    final shortestSide = math.min(size.width, size.height);
    final logoWidth = (shortestSide * 0.42).clamp(128.0, 300.0);
    final kickerSize = (logoWidth * 0.048).clamp(9.0, 14.0);
    final taglineSize = (logoWidth * 0.072).clamp(11.0, 18.0);

    Widget brand = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'RETAILER APP',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.brandRed.withValues(alpha: 0.85),
            fontSize: kickerSize,
            fontWeight: FontWeight.w800,
            letterSpacing: (logoWidth * 0.012).clamp(2.0, 4.0),
          ),
        ),
        SizedBox(height: logoWidth * 0.035),
        Image.asset(
          'assets/images/topitup_logo.png',
          width: logoWidth,
          fit: BoxFit.contain,
          semanticLabel: 'Top it Up logo',
        ),
      ],
    );

    if (!_reduceMotion) {
      final logoBlur = (1 - logoProgress) * 5;
      if (logoBlur > 0.05) {
        brand = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: logoBlur,
            sigmaY: logoBlur,
            tileMode: TileMode.decal,
          ),
          child: brand,
        );
      }
    }

    Widget revealedBrand;
    if (_reduceMotion) {
      revealedBrand = Opacity(opacity: logoProgress, child: brand);
    } else {
      revealedBrand = ClipRect(
        clipper: _HorizontalRevealClipper(logoProgress),
        child: Opacity(
          opacity: logoProgress,
          child: Transform.translate(
            offset: Offset(-20 * (1 - logoProgress), 0),
            child: brand,
          ),
        ),
      );
    }

    Widget tagline = SizedBox(
      width: math.min(logoWidth * 1.35, size.width * 0.9),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'Convenience at your fingertips',
          maxLines: 1,
          style: TextStyle(
            color: const Color(0xFF343434),
            fontSize: taglineSize,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );

    if (!_reduceMotion) {
      final taglineBlur = (1 - taglineProgress) * 4;
      if (taglineBlur > 0.05) {
        tagline = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: taglineBlur,
            sigmaY: taglineBlur,
            tileMode: TileMode.decal,
          ),
          child: tagline,
        );
      }
      tagline = Transform.translate(
        offset: Offset(0, 8 * (1 - taglineProgress)),
        child: tagline,
      );
    }
    tagline = Opacity(opacity: taglineProgress, child: tagline);

    return Center(
      child: RepaintBoundary(
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Opacity(
              opacity: (logoProgress * 0.85).clamp(0.0, 1.0),
              child: Container(
                width: logoWidth * 1.9,
                height: logoWidth * 0.95,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      AppColors.brandRed.withValues(alpha: 0.12),
                      AppColors.brandRed.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                revealedBrand,
                SizedBox(height: logoWidth * 0.105),
                tagline,
              ],
            ),
          ],
        ),
      ),
    );
  }

  _CardPlacement _placementFor(SplashProductSlot slot, Size size) {
    final width = size.width;
    final height = size.height;

    // Keep every card fully inside the screen, with enough room for its glow
    // and shadow. The middle cards sit above the brand block so they never
    // crowd the logo on narrow devices.
    final sideInset = (width * 0.05).clamp(12.0, 44.0);

    switch (slot) {
      case SplashProductSlot.topLeft:
        return _CardPlacement(left: sideInset, top: height * 0.10);
      case SplashProductSlot.topRight:
        return _CardPlacement(right: sideInset, top: height * 0.14);
      case SplashProductSlot.middleLeft:
        return _CardPlacement(left: sideInset, top: height * 0.30);
      case SplashProductSlot.middleRight:
        return _CardPlacement(right: sideInset, top: height * 0.33);
      case SplashProductSlot.bottomLeft:
        return _CardPlacement(left: sideInset, bottom: height * 0.08);
      case SplashProductSlot.bottomRight:
        return _CardPlacement(right: sideInset, bottom: height * 0.06);
    }
  }

  static double _segment(double t, double start, double end) {
    if (end <= start) return t >= end ? 1 : 0;
    return ((t - start) / (end - start)).clamp(0.0, 1.0);
  }

  static double _easeOutCubic(double t) => Curves.easeOutCubic.transform(t);

  static double _easeInOutCubic(double t) => Curves.easeInOutCubic.transform(t);
}

class _CardPlacement {
  const _CardPlacement({this.left, this.top, this.right, this.bottom});

  final double? left;
  final double? top;
  final double? right;
  final double? bottom;
}

/// Reveals its child with a hard-edged horizontal curtain from left to right.
class _HorizontalRevealClipper extends CustomClipper<Rect> {
  const _HorizontalRevealClipper(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * progress, size.height);
  }

  @override
  bool shouldReclip(covariant _HorizontalRevealClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}
