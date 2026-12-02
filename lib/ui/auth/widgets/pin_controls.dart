import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const loginRed = Color(0xFFC71926);
const loginInk = Color(0xFF20242C);
const loginMuted = Color(0xFF858B95);

/// Each key owns its press animation; rapid input never waits for release.
class TactilePinKey extends StatefulWidget {
  const TactilePinKey({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.utility = false,
    this.enabled = true,
    this.reduceMotion = false,
  });
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool utility, enabled, reduceMotion;

  @override
  State<TactilePinKey> createState() => _TactilePinKeyState();
}

class _TactilePinKeyState extends State<TactilePinKey> {
  bool _pressed = false;
  void _press(bool value) {
    if (mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final duration = widget.reduceMotion
        ? Duration.zero
        : Duration(milliseconds: _pressed ? 80 : 140);
    final foreground = _pressed
        ? loginRed
        : widget.utility
        ? loginMuted
        : loginInk;
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: widget.enabled,
        mouseCursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (widget.enabled) widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.enabled ? (_) => _press(true) : null,
          onTapCancel: () => _press(false),
          onTapUp: (_) => _press(false),
          onTap: widget.enabled ? widget.onPressed : null,
          child: AnimatedScale(
            scale: _pressed && !widget.reduceMotion ? .95 : 1,
            duration: duration,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(
                0,
                _pressed && !widget.reduceMotion ? 2 : 0,
                0,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _pressed
                      ? const [Color(0xFFFCE7E9), Color(0xFFFCE7E9)]
                      : widget.utility
                      ? const [Color(0xFFF1F3F6), Color(0xFFF1F3F6)]
                      : const [Colors.white, Color(0xFFFCFCFD)],
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border(
                  top: BorderSide(
                    color: _pressed
                        ? const Color(0xFFEAB3B8)
                        : const Color(0xFFE5E7EC),
                  ),
                  left: BorderSide(
                    color: _pressed
                        ? const Color(0xFFEAB3B8)
                        : const Color(0xFFE5E7EC),
                  ),
                  right: BorderSide(
                    color: _pressed
                        ? const Color(0xFFEAB3B8)
                        : const Color(0xFFE5E7EC),
                  ),
                  bottom: BorderSide(
                    color: _pressed
                        ? const Color(0xFFEAB3B8)
                        : const Color(0xFFE5E7EC),
                    width: _pressed ? 1 : 3,
                  ),
                ),
                boxShadow: _pressed
                    ? []
                    : const [
                        BoxShadow(
                          color: Color(0x0D24334B),
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
              ),
              child: Center(
                child: ExcludeSemantics(
                  child: widget.icon != null
                      ? Icon(widget.icon, color: foreground, size: 23)
                      : Text(
                          widget.label,
                          style: TextStyle(
                            color: foreground,
                            fontSize: widget.utility ? 12 : 27,
                            fontWeight: FontWeight.w600,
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
}

class AnimatedLoginButton extends StatefulWidget {
  const AnimatedLoginButton({
    super.key,
    required this.enabled,
    required this.loading,
    required this.onPressed,
    required this.reduceMotion,
  });
  final bool enabled, loading, reduceMotion;
  final VoidCallback onPressed;
  @override
  State<AnimatedLoginButton> createState() => _AnimatedLoginButtonState();
}

class _AnimatedLoginButtonState extends State<AnimatedLoginButton> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _pressed && !widget.reduceMotion ? .97 : 1,
    duration: widget.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 150),
    child: AnimatedOpacity(
      opacity: widget.enabled || widget.loading ? 1 : .45,
      duration: widget.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 250),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: const Color(0xFF9A0C23),
          boxShadow: widget.enabled && !_pressed
              ? const [
                  BoxShadow(
                    color: Color(0x229A0C23),
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.enabled && !widget.loading ? widget.onPressed : null,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            borderRadius: BorderRadius.circular(15),
            child: Semantics(
              button: true,
              enabled: widget.enabled,
              label: 'Login',
              child: Center(
                child: widget.loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Login',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 21,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
