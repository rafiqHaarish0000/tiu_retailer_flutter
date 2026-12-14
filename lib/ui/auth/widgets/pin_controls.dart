import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class LoginPalette {
  static const background = Color(0xFFF8F7F7);
  static const surface = Color(0xFFFFFFFF);
  static const red = Color(0xFFC81026);
  static const crimson = Color(0xFFB30C26);
  static const activeRed = Color(0xFFDF182D);
  static const ink = Color(0xFF20232B);
  static const secondary = Color(0xFF85828C);
  static const muted = Color(0xFFA09AA2);
  static const border = Color(0xFFEAE5E6);
  static const key = Color(0xFFFAF9FA);
  static const keyBorder = Color(0xFFEAE7E9);
  static const specialKey = Color(0xFFF6F3F4);
  static const pressed = Color(0xFFF9DCE1);
  static const activePin = Color(0xFFFFF3F4);
  static const filledPin = Color(0xFFFFF5F6);
  static const filledBorder = Color(0xFFE6B9C1);
  static const dot = Color(0xFFD8D4D9);
  static const disabled = Color(0xFFEAD1D7);
  static const disabledText = Color(0xFFB2818D);
  static const labelBackground = Color(0xFFF2E8EA);
  static const labelText = Color(0xFF93717A);
  static const promoStart = Color(0xFF123F37);
  static const promoEnd = Color(0xFF207D65);
}

const loginRed = LoginPalette.red;
const loginButtonColor = LoginPalette.crimson;
const loginInk = LoginPalette.ink;
const loginMuted = LoginPalette.secondary;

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
        : Duration(milliseconds: _pressed ? 100 : 200);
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
            scale: _pressed && !widget.reduceMotion ? .92 : 1,
            duration: duration,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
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
                      ? const [LoginPalette.pressed, LoginPalette.pressed]
                      : widget.utility
                      ? const [LoginPalette.specialKey, LoginPalette.specialKey]
                      : const [LoginPalette.key, LoginPalette.key],
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: _pressed
                      ? LoginPalette.filledBorder
                      : LoginPalette.keyBorder,
                ),
              ),
              child: Center(
                child: ExcludeSemantics(
                  child: widget.icon != null
                      ? Icon(widget.icon, color: foreground, size: 23)
                      : Text(
                          widget.label,
                          style: TextStyle(
                            color: foreground,
                            fontSize: widget.utility ? 12 : 24,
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
      opacity: 1,
      duration: widget.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 250),
      child: AnimatedContainer(
        duration: widget.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 280),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: widget.enabled || widget.loading
                ? const [LoginPalette.crimson, LoginPalette.activeRed]
                : const [LoginPalette.disabled, LoginPalette.disabled],
          ),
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
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: widget.loading
                      ? const Row(
                          key: ValueKey('signing-in'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Signing in...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          key: const ValueKey('login-label'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Login',
                              style: TextStyle(
                                color: widget.enabled
                                    ? Colors.white
                                    : LoginPalette.disabledText,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: widget.enabled
                                  ? Colors.white
                                  : LoginPalette.disabledText,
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
    ),
  );
}
