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
      colors: [LoginPalette.promoStart, LoginPalette.promoEnd],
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
        padding: EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Discover more',
                style: TextStyle(
                  color: loginInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Made for your business',
                textAlign: TextAlign.right,
                style: TextStyle(color: LoginPalette.muted, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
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
                  final compact = constraints.maxHeight < 85;
                  final medium = constraints.maxHeight < 120;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: promo.colors),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: compact
                          ? 8
                          : medium
                          ? 12
                          : 17,
                      vertical: compact
                          ? 5
                          : medium
                          ? 8
                          : 17,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Opacity(
                            opacity: .4 + visibility * .6,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Builder(
                                builder: (context) {
                                  final copy = Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        promo.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: .8,
                                          ),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      SizedBox(height: medium ? 3 : 5),
                                      Text(
                                        promo.headline,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: compact
                                              ? 14
                                              : medium
                                              ? 16
                                              : 20,
                                          fontWeight: FontWeight.w800,
                                          height: 1.16,
                                          letterSpacing: -.6,
                                        ),
                                      ),
                                      if (!compact) ...[
                                        SizedBox(height: medium ? 3 : 5),
                                        Text(
                                          promo.description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white.withValues(
                                              alpha: .8,
                                            ),
                                            fontSize: medium ? 9 : 10,
                                            height: 1.2,
                                          ),
                                        ),
                                      ],
                                    ],
                                  );
                                  return compact
                                      ? FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: copy,
                                        )
                                      : copy;
                                },
                              ),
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
        height: 16,
        child: Padding(
          padding: const EdgeInsets.only(top: 7),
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
                    padding: const EdgeInsets.symmetric(horizontal: 6),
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
      ),
    ],
  );
}
