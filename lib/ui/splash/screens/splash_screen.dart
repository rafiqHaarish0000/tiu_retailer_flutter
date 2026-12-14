import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/floating_product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/screens/login_screen.dart';
import '../../onboarding/screens/onboarding_screen.dart';
import '../../navigation/app_routes.dart';
import '../data/splash_config.dart';
import '../data/splash_products.dart';
import '../widgets/splash_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.resuming = false, this.compact = false});
  final bool resuming;
  final bool compact;

  static const animationDuration = SplashConfig.fullDuration;
  static const reducedMotionDuration = SplashConfig.reducedMotionDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final bool _reduceMotion;
  late final List<Widget> _productCards;
  bool _showOnboarding = true;
  bool _navigated = false;
  bool _waitingForInitialization = false;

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
      duration: _reduceMotion || widget.resuming
          ? SplashConfig.reducedMotionDuration
          : widget.compact
          ? SplashConfig.compactDuration
          : SplashConfig.fullDuration,
    );
    _productCards = splashProducts
        .map((product) => FloatingProductCard(product: product))
        .toList(growable: false);
    _run();
  }

  Future<void> _run() async {
    if (widget.resuming) _showOnboarding = false;
    final initialization = widget.resuming
        ? Future<void>.value()
        : _initializeApp();
    // Start the entrance only after the product artwork can paint its first frame.
    // Asset loading is best-effort. Never block navigation on a missing or
    // delayed artwork asset, especially on the lightweight resume splash.
    if (widget.resuming) {
      unawaited(_warmAssets());
    } else {
      await _warmAssets().timeout(const Duration(seconds: 2), onTimeout: () {});
    }
    if (!mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (!_reduceMotion && !widget.resuming) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
    }
    try {
      await _controller.forward().orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    if (!_initializationReady) setState(() => _waitingForInitialization = true);
    await initialization;
    if (!mounted) return;
    _navigate();
  }

  bool _initializationReady = false;
  Future<void> _initializeApp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _showOnboarding = !(prefs.getBool('onboarding_seen') ?? false);
    } catch (_) {
      _showOnboarding = true;
    } finally {
      _initializationReady = true;
    }
  }

  Future<void> _warmAssets() async {
    try {
      await Future.wait<void>([
        rootBundle.load(SplashConfig.logoAsset).then((_) {}),
        for (final product in splashProducts)
          rootBundle.load(product.asset).then((_) {}),
      ]);
    } catch (_) {
      // Asset widgets still show their normal error state if a bundle is missing.
    }
  }

  void _navigate() {
    if (_navigated || !mounted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _navigated = true;
    Navigator.of(context).pushReplacement(
      CircularRevealPageRoute<void>(
        context: context,
        builder: (_) =>
            _showOnboarding ? const OnboardingScreen() : const LoginScreen(),
        duration: _reduceMotion ? Duration.zero : SplashConfig.revealDuration,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _phase(
    double ms,
    double start,
    double end, [
    Curve curve = Curves.easeOutCubic,
  ]) {
    if (_reduceMotion || widget.resuming) return (ms >= start) ? 1 : 0;
    return curve.transform(((ms - start) / (end - start)).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: SplashConfig.warmWhite,
    body: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final ms = _reduceMotion || widget.resuming
            ? 3200 + _controller.value * 2150
            : _controller.value * 5350;
        return Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: SplashBackground(glow: .22 + .78 * _phase(ms, 0, 700)),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  final center = Offset(size.width / 2, size.height * .41);
                  final cardSize = math.min(
                    SplashConfig.cardSize,
                    math.max(49.0, size.width * .16),
                  );
                  final radius = math.min(
                    SplashConfig.orbitRadius,
                    math.min(
                      (size.width - cardSize - 20) / 2,
                      size.height * .22,
                    ),
                  );
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(child: _eyebrow(ms)),
                      Positioned(
                        left: center.dx - radius - 6,
                        top: center.dy - radius - 6,
                        child: Opacity(
                          opacity: _phase(ms, 0, 650),
                          child: OrbitalRings(
                            radius: radius,
                            progress: _phase(ms, 0, 650),
                            rotation:
                                _phase(ms, 1400, 5350, Curves.linear) * .19,
                          ),
                        ),
                      ),
                      ..._orbitCards(ms, center, radius, cardSize),
                      _logo(ms, center, size),
                      _messages(ms, size),
                      _loading(ms, size),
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

  Widget _eyebrow(double ms) {
    final p = _phase(ms, 0, 650);
    final opacity = p;
    return Align(
      alignment: const Alignment(0, -.76),
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - p)),
          child: const SizedBox(
            width: 290,
            child: Text(
              SplashConfig.introduction,
              textAlign: TextAlign.center,
              maxLines: 3,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: SplashConfig.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _orbitCards(
    double ms,
    Offset center,
    double radius,
    double cardSize,
  ) {
    final motion = _phase(ms, 1400, 2500, Curves.easeInOutCubic) * .19;
    return List<Widget>.generate(splashProducts.length, (index) {
      final product = splashProducts[index];
      final enter = _phase(
        ms,
        product.delayMs.toDouble(),
        product.delayMs + 650.0,
      );
      final angle = -math.pi / 2 + product.orbitIndex * math.pi / 4 + motion;
      final float = _reduceMotion
          ? 0.0
          : math.sin(ms / 330 + index * 1.3) * 2.5 * enter;
      final r = radius * enter + float;
      final x = center.dx + math.cos(angle) * r;
      final y = center.dy + math.sin(angle) * r;
      return Positioned(
        left: x - cardSize / 2,
        top: y - cardSize / 2,
        child: Opacity(
          opacity: enter,
          child: Transform.scale(
            scale: .35 + .65 * enter,
            child: SizedBox(
              width: cardSize,
              height: cardSize,
              child: RepaintBoundary(child: _productCards[index]),
            ),
          ),
        ),
      );
    });
  }

  Widget _logo(double ms, Offset center, Size size) {
    final width = math.min(size.width * .37, 140.0);
    final height = width * 68 / 311;
    return Positioned(
      left: center.dx - width / 2,
      top: center.dy - height / 2,
      child: Image.asset(
        SplashConfig.logoAsset,
        width: width,
        height: height,
        fit: BoxFit.contain,
        semanticLabel: 'Top it Up Retailer logo',
      ),
    );
  }

  Widget _messages(double ms, Size size) {
    final first = _phase(ms, 700, 1250);
    final second = _phase(ms, 820, 1370);
    final top = (size.height * .68)
        .clamp(0.0, math.max(0.0, size.height - 155))
        .toDouble();
    return Positioned(
      left: 16,
      right: 16,
      top: top,
      child: _messageLines(
        SplashConfig.initialHeadline.split('\n'),
        first,
        second,
      ),
    );
  }

  Widget _messageLines(List<String> lines, double first, double second) {
    Widget line(String text, double p) {
      return SizedBox(
        height: 32,
        child: ClipRect(
          child: Opacity(
            opacity: p,
            child: Transform.translate(
              offset: Offset(0, 14 * (1 - p)),
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(
                  sigmaX: 4 * (1 - p),
                  sigmaY: 4 * (1 - p),
                ),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 24,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.9,
                    color: SplashConfig.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(children: [line(lines[0], first), line(lines[1], second)]);
  }

  Widget _loading(double ms, Size size) {
    final ready = _phase(ms, 4600, 5100);
    final progress = Curves.easeInOut.transform(
      (_controller.value * 5350 / 5200).clamp(0.0, 1.0),
    );
    return Positioned(
      left: 0,
      right: 0,
      bottom: math.max(16, size.height * .055),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 104,
            height: 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  const ColoredBox(
                    color: Color(0xFFEDDEE1),
                    child: SizedBox.expand(),
                  ),
                  SizedBox(
                    key: const ValueKey('splash_progress_fill'),
                    width: 104 * progress,
                    height: 3,
                    child: const ColoredBox(color: SplashConfig.red),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: 1 - ready,
                child: _loadingLabel('INITIALIZING EXPERIENCE'),
              ),
              Opacity(
                opacity: ready,
                child: _loadingLabel(
                  _waitingForInitialization
                      ? 'PREPARING EXPERIENCE'
                      : 'READY TO EMPOWER',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _loadingLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: 9,
      fontWeight: FontWeight.w600,
      letterSpacing: 1,
      color: SplashConfig.muted,
    ),
  );
}
