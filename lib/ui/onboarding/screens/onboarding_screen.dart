import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/screens/login_screen.dart';
import '../../navigation/app_routes.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final _pageController = PageController();
  late final AnimationController _entry;
  late final bool _reduceMotion;
  double _page = 0;
  int _index = 0;

  static const _slides = <OnboardingSlideData>[
    OnboardingSlideData(
      background: Color(0xFF204A3D),
      accent: Color(0xFF27644E),
      word: 'GROW',
      category: 'YOUR RETAIL UNIVERSE',
      lineOne: 'Small shop.',
      lineTwo: 'Big ambitions.',
      description:
          'Everything your business needs to move forward, brought together in one powerful app.',
      kind: IllustrationKind.store,
    ),
    OnboardingSlideData(
      background: Color(0xFF213B88),
      accent: Color(0xFF3157B9),
      word: 'PAY',
      category: 'SUPPLIER PAYMENTS',
      lineOne: 'Less effort.',
      lineTwo: 'More control.',
      description:
          'Simplify supplier payments and spend more time doing what matters — growing your business.',
      kind: IllustrationKind.wallet,
    ),
    OnboardingSlideData(
      background: Color(0xFFA94C24),
      accent: Color(0xFFB54F26),
      word: 'GO',
      category: 'QUICKBUS',
      lineOne: 'Go further.',
      lineTwo: 'Earn more.',
      description:
          'Connect customers to their next journey with convenient bus ticket booking.',
      kind: IllustrationKind.bus,
    ),
    OnboardingSlideData(
      background: Color(0xFF4A306F),
      accent: Color(0xFF7049A5),
      word: 'MORE',
      category: 'VAS APP',
      lineOne: 'Everyday needs.',
      lineTwo: 'New possibilities.',
      description:
          'Offer more digital services and make your shop the go-to destination for your customers.',
      kind: IllustrationKind.phone,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    _entry = AnimationController(
      vsync: this,
      duration: _reduceMotion
          ? const Duration(milliseconds: 1)
          : const Duration(milliseconds: 900),
    )..forward();
    _pageController.addListener(_handlePage);
  }

  void _handlePage() {
    if (!mounted) return;
    final page = _pageController.hasClients
        ? (_pageController.page ?? 0.0)
        : 0.0;
    setState(() {
      _page = page;
      _index = page.round().clamp(0, _slides.length - 1);
    });
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context).pushReplacement(
      CircularRevealPageRoute<void>(
        context: context,
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  void _goTo(int index) {
    if (index == _index || !_pageController.hasClients) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 900),
      curve: const Cubic(0.2, 0.8, 0.2, 1),
    );
  }

  void _next() {
    if (_index == _slides.length - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 900),
      curve: const Cubic(0.2, 0.8, 0.2, 1),
    );
  }

  @override
  void dispose() {
    _pageController.removeListener(_handlePage);
    _pageController.dispose();
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFFAF9F5),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF9F5),
        body: AnimatedBuilder(
          animation: Listenable.merge([_pageController, _entry]),
          builder: (context, _) => PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            itemBuilder: (context, index) => EditorialSlide(
              data: _slides[index],
              index: index,
              page: _page,
              entryProgress: _entry.value,
              reduceMotion: _reduceMotion,
              currentIndex: _index,
              onNext: _next,
              onSkip: _finish,
              onSelect: _goTo,
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingSlideData {
  const OnboardingSlideData({
    required this.background,
    required this.accent,
    required this.word,
    required this.category,
    required this.lineOne,
    required this.lineTwo,
    required this.description,
    required this.kind,
  });
  final Color background, accent;
  final String word, category, lineOne, lineTwo, description;
  final IllustrationKind kind;
}

enum IllustrationKind { store, wallet, bus, phone }

class EditorialSlide extends StatelessWidget {
  const EditorialSlide({
    super.key,
    required this.data,
    required this.index,
    required this.page,
    required this.entryProgress,
    required this.reduceMotion,
    required this.currentIndex,
    required this.onNext,
    required this.onSkip,
    required this.onSelect,
  });
  final OnboardingSlideData data;
  final int index;
  final double page;
  final double entryProgress;
  final bool reduceMotion;
  final int currentIndex;
  final VoidCallback onNext, onSkip;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final compact = size.height < 650;
        final heroHeight = size.height * (compact ? .45 : .57);
        final panelTop = size.height * (compact ? .42 : .55);
        final delta = index - page;
        final distance = delta.abs().clamp(0.0, 1.0).toDouble();
        final visible = (1 - distance).clamp(0.0, 1.0).toDouble();
        final entry = Curves.easeOutCubic.transform(entryProgress);
        final sceneProgress = index == 0 && page == 0 ? entry : visible;
        final safeTop = MediaQuery.paddingOf(context).top;
        final illustrationSize = math.min(
          size.width * 1.05,
          compact ? 390.0 : 460.0,
        );
        final illustrationTop = safeTop + (compact ? 58.0 : 106.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Keep the background opaque and rectangular throughout page motion.
            Container(height: heroHeight + 2, color: data.background),
            Positioned(
              top: safeTop + 54,
              left: -size.width * .05 + (reduceMotion ? 0 : delta * 80),
              child: Text(
                data.word,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .09),
                  fontSize: size.width * .35,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -9,
                  height: .85,
                ),
              ),
            ),
            Positioned(
              top: illustrationTop,
              left:
                  (size.width - illustrationSize) / 2 +
                  (reduceMotion ? 0 : delta * size.width * .20),
              child: RectReveal(
                progress: sceneProgress,
                child: Transform.rotate(
                  angle: reduceMotion ? 0 : delta * .08 * (1 - visible),
                  child: Transform.scale(
                    scale: reduceMotion ? 1 : 1 + (1 - visible) * .15,
                    child: RepaintBoundary(
                      child: SizedBox(
                        width: illustrationSize,
                        height: illustrationSize * .9,
                        child: OnboardingArtwork(kind: data.kind),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: safeTop + 16,
              left: 26,
              right: 26,
              child: _Header(onSkip: onSkip),
            ),
            Positioned(
              top: panelTop,
              left: 0,
              right: 0,
              bottom: 0,
              child: _SlideTextEntrance(
                key: ValueKey(index),
                active: currentIndex == index,
                reduceMotion: reduceMotion,
                builder: (progress) => EditorialContentPanel(
                  data: data,
                  progress: progress,
                  compact: compact,
                  currentIndex: currentIndex,
                  onNext: onNext,
                  onSelect: onSelect,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Start the copy reveal when the incoming slide becomes dominant. A time-based
/// timeline lets the text keep rising after even a fast swipe has settled.
class _SlideTextEntrance extends StatefulWidget {
  const _SlideTextEntrance({
    super.key,
    required this.active,
    required this.reduceMotion,
    required this.builder,
  });
  final bool active;
  final bool reduceMotion;
  final Widget Function(double) builder;

  @override
  State<_SlideTextEntrance> createState() => _SlideTextEntranceState();
}

class _SlideTextEntranceState extends State<_SlideTextEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _updateEntrance();
  }

  @override
  void didUpdateWidget(covariant _SlideTextEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _updateEntrance();
    }
  }

  void _updateEntrance() {
    if (widget.reduceMotion) {
      _controller.value = 1;
    } else if (widget.active) {
      _controller.forward(from: 0);
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => widget.builder(_controller.value),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.onSkip});
  final VoidCallback onSkip;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Image.asset(
        'assets/images/topitup_logo.png',
        width: 118,
        fit: BoxFit.contain,
        color: Colors.white,
      ),
      TextButton(
        onPressed: onSkip,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          minimumSize: const Size(0, 32),
          backgroundColor: Colors.white.withValues(alpha: .12),
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: .25)),
          shape: const StadiumBorder(),
        ),
        child: const Text(
          'SKIP',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.2,
          ),
        ),
      ),
    ],
  );
}

class EditorialContentPanel extends StatelessWidget {
  const EditorialContentPanel({
    super.key,
    required this.data,
    required this.progress,
    required this.compact,
    required this.currentIndex,
    required this.onNext,
    required this.onSelect,
  });
  final OnboardingSlideData data;
  final double progress;
  final bool compact;
  final int currentIndex;
  final VoidCallback onNext;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    final p = progress;
    final headingSize = compact
        ? 31.0
        : (MediaQuery.sizeOf(context).width * .112)
              .clamp(37.0, 44.0)
              .toDouble();
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFAF9F5),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(
        30,
        compact ? 22 : 30,
        30,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Opacity(
            opacity: p,
            child: Transform.translate(
              offset: Offset(0, (1 - p) * 10),
              child: Text(
                data.category,
                style: TextStyle(
                  color: data.accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 10 : 14),
          MaskedHeadingLine(
            text: data.lineOne,
            color: const Color(0xFF181818),
            progress: p,
            delay: .14,
            fontSize: headingSize,
          ),
          MaskedHeadingLine(
            text: data.lineTwo,
            color: data.accent,
            progress: p,
            delay: .25,
            fontSize: headingSize,
          ),
          SizedBox(height: compact ? 8 : 16),
          VerticalRevealText(
            text: data.description,
            progress: p,
            delay: .36,
            fontSize: compact ? 13 : 14.5,
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: SegmentedPagination(
                  currentIndex: currentIndex,
                  accent: data.accent,
                  onSelect: onSelect,
                ),
              ),
              AnimatedNextButton(
                finalPage: currentIndex == 3,
                compact: compact,
                onPressed: onNext,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MaskedHeadingLine extends StatelessWidget {
  const MaskedHeadingLine({
    super.key,
    required this.text,
    required this.color,
    required this.progress,
    required this.delay,
    required this.fontSize,
  });
  final String text;
  final Color color;
  final double progress, delay, fontSize;
  @override
  Widget build(BuildContext context) {
    final local = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
    final p = Curves.easeOutCubic.transform(local);
    return ClipRect(
      child: SizedBox(
        width: double.infinity,
        height: fontSize * 1.08,
        child: LayoutBuilder(
          builder: (context, constraints) => Transform.translate(
            offset: Offset(0, fontSize * 1.1 * (1 - p)),
            child: Opacity(
              opacity: p,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  text,
                  maxLines: 1,
                  style: TextStyle(
                    color: color,
                    fontSize: fontSize,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class VerticalRevealText extends StatelessWidget {
  const VerticalRevealText({
    super.key,
    required this.text,
    required this.progress,
    required this.delay,
    required this.fontSize,
  });
  final String text;
  final double progress;
  final double delay;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final local = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
    final p = Curves.easeOutCubic.transform(local);
    return ClipRect(
      child: Transform.translate(
        offset: Offset(0, fontSize * 1.2 * (1 - p)),
        child: Opacity(
          opacity: p,
          child: Text(
            text,
            style: TextStyle(
              color: const Color(0xFF696965),
              fontSize: fontSize,
              height: 1.58,
              letterSpacing: .1,
            ),
          ),
        ),
      ),
    );
  }
}

class SegmentedPagination extends StatelessWidget {
  const SegmentedPagination({
    super.key,
    required this.currentIndex,
    required this.accent,
    required this.onSelect,
  });
  final int currentIndex;
  final Color accent;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    return FittedBox(
      alignment: Alignment.centerLeft,
      fit: BoxFit.scaleDown,
      child: Row(
        children: List.generate(
          4,
          (index) => Semantics(
            button: true,
            label: 'Go to slide ${index + 1}',
            child: GestureDetector(
              onTap: () => onSelect(index),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 3,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                  margin: const EdgeInsets.only(right: 5),
                  width: index == currentIndex ? 39 : 24,
                  height: 5,
                  decoration: BoxDecoration(
                    color: index == currentIndex
                        ? accent
                        : index < currentIndex
                        ? const Color(0xFFA8A8A0)
                        : const Color(0xFFDEDED7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedNextButton extends StatelessWidget {
  const AnimatedNextButton({
    super.key,
    required this.finalPage,
    required this.compact,
    required this.onPressed,
  });
  final bool finalPage;
  final bool compact;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: finalPage ? 'Get started' : 'Next slide',
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
          width: finalPage ? (compact ? 142 : 162) : (compact ? 56 : 64),
          height: compact ? 56 : 64,
          decoration: BoxDecoration(
            color: const Color(0xFF181818),
            borderRadius: BorderRadius.all(Radius.circular(compact ? 28 : 32)),
          ),
          child: Center(
            child: finalPage
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'GET STARTED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  )
                : const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 27,
                  ),
          ),
        ),
      ),
    ),
  );
}

class RectReveal extends StatelessWidget {
  const RectReveal({super.key, required this.progress, required this.child});
  final double progress;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      ClipRect(clipper: RectRevealClipper(progress), child: child);
}

class RectRevealClipper extends CustomClipper<Rect> {
  const RectRevealClipper(this.progress);
  final double progress;
  @override
  Rect getClip(Size size) => Rect.fromLTWH(
    size.width * (1 - progress),
    0,
    size.width * progress,
    size.height,
  );
  @override
  bool shouldReclip(covariant RectRevealClipper oldClipper) =>
      oldClipper.progress != progress;
}

class OnboardingArtwork extends StatelessWidget {
  const OnboardingArtwork({super.key, required this.kind});
  static const sharedAsset = 'assets/images/onboarding.svg';
  static final Future<bool> _sharedAssetAvailable = _checkSharedAsset();
  final IllustrationKind kind;

  static Future<bool> _checkSharedAsset() async {
    try {
      await rootBundle.load(sharedAsset);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _sharedAssetAvailable,
      builder: (context, snapshot) {
        if (snapshot.data == true) {
          return SvgPicture.asset(
            sharedAsset,
            fit: BoxFit.contain,
            semanticsLabel: 'Top it Up onboarding illustration',
          );
        }
        return CustomPaint(painter: ProductIllustrationPainter(kind: kind));
      },
    );
  }
}

/// The approved reference SVGs were not included in this repository. This
/// painter is isolated so supplied SVG artwork can replace it without changing
/// layout, motion or persistence logic.
class ProductIllustrationPainter extends CustomPainter {
  const ProductIllustrationPainter({required this.kind});
  final IllustrationKind kind;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 420;
    canvas.save();
    canvas.translate(size.width / 2, size.height * .28);
    canvas.scale(scale);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 150), width: 320, height: 24),
      Paint()..color = Colors.black.withValues(alpha: .20),
    );
    switch (kind) {
      case IllustrationKind.store:
        _store(canvas);
      case IllustrationKind.wallet:
        _wallet(canvas);
      case IllustrationKind.bus:
        _bus(canvas);
      case IllustrationKind.phone:
        _phone(canvas);
    }
    canvas.restore();
  }

  void _store(Canvas c) {
    final front = Paint()..color = const Color(0xFFE7C88E);
    final side = Paint()..color = const Color(0xFFB6C3A5);
    final roof = Paint()..color = const Color(0xFFD6B679);
    final window = Paint()..color = const Color(0xFF3A594C);
    final door = Paint()..color = const Color(0xFF305145);
    c.drawPath(
      Path()
        ..moveTo(-145, -56)
        ..lineTo(62, -100)
        ..lineTo(155, -44)
        ..lineTo(-54, 12)
        ..close(),
      roof,
    );
    c.drawPath(
      Path()
        ..moveTo(62, -100)
        ..lineTo(155, -44)
        ..lineTo(155, 95)
        ..lineTo(62, 125)
        ..close(),
      side,
    );
    c.drawPath(
      Path()
        ..moveTo(-145, -56)
        ..lineTo(62, -100)
        ..lineTo(62, 125)
        ..lineTo(-145, 78)
        ..close(),
      front,
    );
    c.drawRect(const Rect.fromLTWH(-118, -18, 54, 63), window);
    c.drawRect(const Rect.fromLTWH(-50, -32, 54, 63), window);
    c.drawRect(const Rect.fromLTWH(17, -45, 34, 106), door);
    c.drawRect(
      const Rect.fromLTWH(42, -77, 91, 38),
      Paint()..color = const Color(0xFFF5F2DB),
    );
    for (var i = 0; i < 4; i++) {
      c.drawRect(
        Rect.fromLTWH(42 + i * 23, -77, 11, 38),
        Paint()
          ..color = i.isEven
              ? const Color(0xFFE5A348)
              : const Color(0xFFF5F2DB),
      );
    }
    c.drawRect(
      const Rect.fromLTWH(-12, -89, 44, 18),
      Paint()..color = const Color(0xFF305145),
    );
    c.drawCircle(
      const Offset(132, 116),
      15,
      Paint()..color = const Color(0xFFD99B68),
    );
    c.drawLine(
      const Offset(132, 105),
      const Offset(122, 82),
      Paint()
        ..color = const Color(0xFF9CC789)
        ..strokeWidth = 7,
    );
    c.drawLine(
      const Offset(132, 105),
      const Offset(142, 80),
      Paint()
        ..color = const Color(0xFF9CC789)
        ..strokeWidth = 7,
    );
  }

  void _wallet(Canvas c) {
    final wallet = Paint()..color = const Color(0xFF416BD7);
    c.save();
    c.rotate(-.10);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-140, -35, 260, 145),
        const Radius.circular(28),
      ),
      Paint()..color = const Color(0xFF12285F),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-113, -22, 245, 124),
        const Radius.circular(22),
      ),
      wallet,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-104, 5, 215, 92),
        const Radius.circular(15),
      ),
      Paint()..color = const Color(0xFF25499F),
    );
    c.drawCircle(
      const Offset(55, 48),
      28,
      Paint()..color = const Color(0xFFFFCE6C),
    );
    c.restore();
    c.save();
    c.rotate(.12);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(56, -137, 120, 76),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFFD8E6FF),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(90, -100, 120, 76),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFFA4BAFF),
    );
    c.drawRect(
      const Rect.fromLTWH(111, -74, 28, 18),
      Paint()..color = const Color(0xFFFFCE6C),
    );
    c.restore();
    c.drawCircle(
      const Offset(-126, 120),
      31,
      Paint()..color = const Color(0xFFFFCE6C),
    );
    c.drawCircle(
      const Offset(-126, 120),
      24,
      Paint()..color = const Color(0xFFC48B31),
    );
    c.drawCircle(
      const Offset(-126, 120),
      18,
      Paint()..color = const Color(0xFFFFCE6C),
    );
  }

  void _bus(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(-190, 148)
        ..lineTo(185, 52)
        ..lineTo(185, 82)
        ..lineTo(-190, 178)
        ..close(),
      Paint()..color = const Color(0xFF733719),
    );
    c.drawPath(
      Path()
        ..moveTo(-175, 140)
        ..lineTo(170, 52)
        ..lineTo(170, 62)
        ..lineTo(-175, 152)
        ..close(),
      Paint()..color = const Color(0xFFF4B579),
    );
    c.save();
    c.rotate(-.06);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-150, -60, 290, 130),
        const Radius.circular(28),
      ),
      Paint()..color = const Color(0xFFF6B744),
    );
    c.drawPath(
      Path()
        ..moveTo(-150, 20)
        ..lineTo(140, -3)
        ..lineTo(140, 70)
        ..lineTo(-150, 70)
        ..close(),
      Paint()..color = const Color(0xFFE79A29),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-107, -28, 205, 56),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFF314A55),
    );
    c.drawCircle(
      const Offset(-88, 75),
      24,
      Paint()..color = const Color(0xFF314A55),
    );
    c.drawCircle(
      const Offset(95, 75),
      24,
      Paint()..color = const Color(0xFF314A55),
    );
    c.drawCircle(
      const Offset(-88, 75),
      10,
      Paint()..color = const Color(0xFFFFE3A2),
    );
    c.drawCircle(
      const Offset(95, 75),
      10,
      Paint()..color = const Color(0xFFFFE3A2),
    );
    c.restore();
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(116, -126, 82, 102),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFFFF2D8),
    );
  }

  void _phone(Canvas c) {
    c.save();
    c.rotate(-.13);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-105, -158, 210, 320),
        const Radius.circular(30),
      ),
      Paint()..color = const Color(0xFF211738),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-88, -138, 176, 277),
        const Radius.circular(22),
      ),
      Paint()..color = const Color(0xFFEEE6FF),
    );
    c.drawRect(
      const Rect.fromLTWH(-70, -102, 140, 62),
      Paint()..color = const Color(0xFF9673D0),
    );
    c.drawRect(
      const Rect.fromLTWH(-64, -20, 57, 45),
      Paint()..color = const Color(0xFFD7C7F1),
    );
    c.drawRect(
      const Rect.fromLTWH(3, -20, 57, 45),
      Paint()..color = const Color(0xFFD7C7F1),
    );
    c.drawCircle(
      const Offset(0, 110),
      8,
      Paint()..color = const Color(0xFFB89DDC),
    );
    c.restore();
    c.drawPath(
      Path()
        ..moveTo(88, -128)
        ..lineTo(130, -86)
        ..lineTo(111, -86)
        ..lineTo(139, -40)
        ..lineTo(78, -89)
        ..lineTo(96, -89)
        ..close(),
      Paint()..color = const Color(0xFFFFDB77),
    );
  }

  @override
  bool shouldRepaint(covariant ProductIllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind;
}
