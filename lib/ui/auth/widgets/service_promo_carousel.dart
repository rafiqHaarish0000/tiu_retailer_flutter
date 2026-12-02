import 'package:flutter/material.dart';

import '../../onboarding/screens/onboarding_screen.dart';
import 'pin_controls.dart';

class ServicePromoCarousel extends StatefulWidget {
  const ServicePromoCarousel({
    super.key,
    required this.reduceMotion,
    this.entranceProgress = 1,
  });
  final bool reduceMotion;
  final double entranceProgress;

  @override
  State<ServicePromoCarousel> createState() => _ServicePromoCarouselState();
}

class _ServicePromoCarouselState extends State<ServicePromoCarousel> {
  final _controller = PageController();
  double _page = 0;
  static const _promos = [
    (
      label: 'SUPPLIER PAYMENTS',
      headline: 'Pay smarter.\nGrow faster.',
      description: 'Explore supplier payment services.',
      colors: [Color(0xFF174F3E), Color(0xFF248567)],
      kind: IllustrationKind.wallet,
    ),
    (
      label: 'QUICKBUS',
      headline: 'More journeys.\nMore possibilities.',
      description: 'A preview of QuickBus.',
      colors: [Color(0xFF9F441C), Color(0xFFE49336)],
      kind: IllustrationKind.bus,
    ),
    (
      label: 'VAS APP',
      headline: 'More services.\nMore opportunities.',
      description: 'Discover the VAS App concept.',
      colors: [Color(0xFF48317A), Color(0xFF8760C4)],
      kind: IllustrationKind.phone,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() => setState(() => _page = _controller.page ?? 0);
  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: Text(
          'Discover more with Top it Up',
          style: TextStyle(
            color: loginInk,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: PageView.builder(
            controller: _controller,
            itemCount: _promos.length,
            itemBuilder: (context, index) {
              final promo = _promos[index];
              final delta = index - _page;
              final visibility = (1 - delta.abs()).clamp(0.0, 1.0);
              final entrance = widget.reduceMotion
                  ? 1.0
                  : Curves.easeOutCubic.transform(widget.entranceProgress);
              return LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 145;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: promo.colors),
                    ),
                    padding: EdgeInsets.all(compact ? 10 : 14),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Opacity(
                            opacity: .4 + visibility * .6,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  promo.label,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: .8),
                                    fontSize: compact ? 8 : 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  promo.headline,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: compact ? 16 : 19,
                                    fontWeight: FontWeight.w800,
                                    height: 1.05,
                                    letterSpacing: -.4,
                                  ),
                                ),
                                if (!compact) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    promo.description,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: .8),
                                      fontSize: 10,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Opacity(
                            opacity: entrance * (.4 + visibility * .6),
                            child: Transform.translate(
                              offset: Offset(
                                widget.reduceMotion
                                    ? 0
                                    : 20 * (1 - entrance) + delta * 20,
                                0,
                              ),
                              child: Transform.rotate(
                                angle: widget.reduceMotion
                                    ? 0
                                    : .087 * (1 - entrance) + delta * .04,
                                child: RepaintBoundary(
                                  child: OnboardingArtwork(kind: promo.kind),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
      SizedBox(
        height: 24,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (index) => Semantics(
              button: true,
              label: 'Show ${_promos[index].label} banner',
              selected: _page.round() == index,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _controller.animateToPage(
                  index,
                  duration: Duration(
                    milliseconds: widget.reduceMotion ? 1 : 450,
                  ),
                  curve: Curves.easeOutCubic,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 9,
                  ),
                  child: AnimatedContainer(
                    duration: Duration(
                      milliseconds: widget.reduceMotion ? 0 : 250,
                    ),
                    curve: Curves.easeInOut,
                    width: _page.round() == index ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _page.round() == index
                          ? loginRed
                          : const Color(0xFFD7DBE1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
