import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pin_controls.dart';

class PremiumPinCard extends StatelessWidget {
  const PremiumPinCard({
    super.key,
    required this.filled,
    required this.active,
    required this.digit,
    required this.visible,
    required this.reduceMotion,
    this.errorHighlighted = false,
  });
  final bool filled, active, visible, reduceMotion, errorHighlighted;
  final String digit;

  @override
  Widget build(BuildContext context) {
    final border = errorHighlighted || active
        ? loginRed
        : filled
        ? LoginPalette.filledBorder
        : LoginPalette.dot;
    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 180),
      height: 52,
      decoration: BoxDecoration(
        color: active
            ? LoginPalette.activePin
            : filled
            ? LoginPalette.filledPin
            : LoginPalette.key,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: border,
          width: active || errorHighlighted ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: active || errorHighlighted
                ? const Color(0x12C71926)
                : const Color(0x0A24334B),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: border.withValues(alpha: .3),
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: ExcludeSemantics(
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            reverseDuration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 170),
            transitionBuilder: (child, animation) => AnimatedBuilder(
              animation: animation,
              child: child,
              builder: (context, child) {
                final t = animation.value;
                final double scale;
                if (animation.status == AnimationStatus.reverse) {
                  scale = .6 + .4 * t;
                } else {
                  scale = TweenSequence<double>([
                    TweenSequenceItem(
                      tween: Tween(
                        begin: .6,
                        end: 1.15,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                      weight: 64,
                    ),
                    TweenSequenceItem(
                      tween: Tween(
                        begin: 1.15,
                        end: 1.0,
                      ).chain(CurveTween(curve: Curves.easeOut)),
                      weight: 36,
                    ),
                  ]).transform(t);
                }
                return FadeTransition(
                  opacity: animation,
                  child: Transform.scale(scale: scale, child: child),
                );
              },
            ),
            child: filled && visible
                ? Text(
                    digit,
                    key: const ValueKey('visible-digit'),
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w600,
                      color: loginRed,
                      height: 1,
                    ),
                  )
                : Container(
                    key: ValueKey(filled ? 'filled-dot' : 'placeholder'),
                    width: filled ? 12 : 7,
                    height: filled ? 12 : 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled
                          ? loginRed
                          : active
                          ? loginRed
                          : LoginPalette.dot,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class PinVisibilityButton extends StatefulWidget {
  const PinVisibilityButton({
    super.key,
    required this.visible,
    required this.onPressed,
    required this.reduceMotion,
  });
  final bool visible, reduceMotion;
  final VoidCallback? onPressed;
  @override
  State<PinVisibilityButton> createState() => _PinVisibilityButtonState();
}

class _PinVisibilityButtonState extends State<PinVisibilityButton> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    height: 52,
    child: Center(
      child: AnimatedScale(
        scale: _pressed && !widget.reduceMotion ? .92 : 1,
        duration: widget.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 140),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    widget.onPressed!();
                  },
            onHighlightChanged: (value) => setState(() => _pressed = value),
            borderRadius: BorderRadius.circular(12),
            child: Tooltip(
              message: widget.visible ? 'Hide PIN' : 'Show PIN',
              child: Semantics(
                button: true,
                enabled: widget.onPressed != null,
                label: widget.visible ? 'Hide PIN' : 'Show PIN',
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: AnimatedContainer(
                      duration: widget.reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 140),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _pressed
                            ? const Color(0xFFFCE7E9)
                            : const Color(0xFFEEF0F3),
                        border: Border.all(color: const Color(0xFFE2E5EA)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ExcludeSemantics(
                        child: AnimatedSwitcher(
                          duration: widget.reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: .8,
                                    end: 1,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: Icon(
                            widget.visible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            key: ValueKey(widget.visible),
                            size: 22,
                            color: const Color(0xFF737B86),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class AnimatedPinCardRow extends StatelessWidget {
  const AnimatedPinCardRow({
    super.key,
    required this.pin,
    required this.visible,
    required this.onToggleVisibility,
    required this.entrance,
    required this.reduceMotion,
    this.errorHighlighted = false,
  });
  final String pin;
  final bool visible, reduceMotion, errorHighlighted;
  final VoidCallback? onToggleVisibility;
  final Animation<double> entrance;

  Widget _reveal(Widget child, int start, int end) => AnimatedBuilder(
    animation: entrance,
    child: child,
    builder: (context, child) {
      final p = reduceMotion
          ? 1.0
          : Interval(
              start / 1500,
              end / 1500,
              curve: const Cubic(.16, 1, .3, 1),
            ).transform(entrance.value);
      return Opacity(
        opacity: p,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - p)),
          child: Transform.scale(scale: .92 + .08 * p, child: child),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gap = constraints.maxWidth < 300 ? 8.0 : 10.0;
          return Semantics(
            container: true,
            explicitChildNodes: true,
            label: '${pin.length} of 4 PIN digits entered',
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    Expanded(
                      child: _reveal(
                        PremiumPinCard(
                          key: ValueKey('pin-card-$i'),
                          filled: i < pin.length,
                          active: i == pin.length,
                          digit: i < pin.length ? pin[i] : '',
                          visible: visible,
                          reduceMotion: reduceMotion,
                          errorHighlighted: errorHighlighted,
                        ),
                        300 + i * 60,
                        700 + i * 60,
                      ),
                    ),
                    SizedBox(width: gap),
                  ],
                  _reveal(
                    PinVisibilityButton(
                      visible: visible,
                      onPressed: onToggleVisibility,
                      reduceMotion: reduceMotion,
                    ),
                    540,
                    940,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
