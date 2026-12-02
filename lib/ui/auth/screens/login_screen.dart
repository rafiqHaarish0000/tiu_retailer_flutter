import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../dashboard/screens/dashboard_screen.dart';
import '../widgets/pin_controls.dart';
import '../widgets/premium_pin_cards.dart';
import '../widgets/service_promo_carousel.dart';

/// Return normally only after server-side verification and session creation.
/// Reject with [PinAuthenticationException] to display a safe server message.
typedef PinAuthenticator = Future<void> Function(String pin);

class PinAuthenticationException implements Exception {
  const PinAuthenticationException(this.message);
  final String message;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.authenticate,
    this.onForgotPin,
    this.onSupport,
  });
  final PinAuthenticator? authenticate;
  final VoidCallback? onForgotPin;
  final VoidCallback? onSupport;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _entrance;
  String _pin = '';
  bool _visible = false;
  bool _loading = false;
  bool _reduceMotion = false;
  int _errorSequence = 0;
  Timer? _visibilityTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _entrance.value = 1;
    } else if (_entrance.value == 0 && !_entrance.isAnimating) {
      _entrance.forward();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && mounted) {
      _visibilityTimer?.cancel();
      setState(() {
        _pin = '';
        _visible = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _entrance.dispose();
    _visibilityTimer?.cancel();
    _pin = '';
    super.dispose();
  }

  void _input(String key) {
    if (_loading) return;
    final next = switch (key) {
      'Clear' => '',
      'Backspace' => _pin.isEmpty ? '' : _pin.substring(0, _pin.length - 1),
      _ =>
        _pin.length < 4 && RegExp(r'^\d$').hasMatch(key) ? '$_pin$key' : _pin,
    };
    if (next == _pin) return;
    HapticFeedback.selectionClick();
    setState(() => _pin = next);
  }

  Future<void> _login() async {
    if (_pin.length != 4 || _loading) return;
    if (widget.authenticate == null) {
      _showMessage(
        'PIN sign-in is not available yet. Please try again once your retailer access has been connected.',
      );
      return;
    }
    setState(() {
      _loading = true;
      _visible = false;
    });
    try {
      await widget.authenticate!(_pin);
      if (!mounted) return;
      _pin = '';
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _pin = '';
        _errorSequence++;
      });
      HapticFeedback.lightImpact();
      _showMessage(
        error is PinAuthenticationException
            ? error.message
            : 'Unable to sign in. Please try again.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _toggleVisibility() {
    _visibilityTimer?.cancel();
    setState(() => _visible = !_visible);
    if (_visible) {
      _visibilityTimer = Timer(const Duration(seconds: 5), () {
        if (mounted) setState(() => _visible = false);
      });
    }
  }

  void _info({required bool recovery}) {
    final callback = recovery ? widget.onForgotPin : widget.onSupport;
    if (callback != null) {
      callback();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recovery ? 'PIN recovery' : 'Retailer support',
                style: const TextStyle(
                  color: loginInk,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                recovery
                    ? 'PIN recovery is not available in this version. Your PIN cannot be reset here yet.'
                    : 'Enter your four-digit retailer PIN using the keypad, then tap Login. Support contact details have not been configured in this version.',
                style: const TextStyle(color: loginMuted, height: 1.5),
              ),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reveal(
    Widget child,
    int start,
    int end, {
    double y = 12,
    double scale = 1,
  }) => LoginEntranceAnimation(
    controller: _entrance,
    start: start,
    end: end,
    offsetY: y,
    initialScale: scale,
    child: child,
  );

  Widget _branding(ResponsiveLoginMetrics m) => SizedBox(
    height: m.headerHeight,
    child: Stack(
      alignment: Alignment.topCenter,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _entrance,
              child: Image.asset(
                'assets/images/topitup_logo.png',
                width: m.logoWidth,
                height: m.logoWidth * 68 / 311,
                fit: BoxFit.contain,
                semanticLabel: 'Top it Up',
              ),
              builder: (context, child) {
                final p = const Interval(
                  0,
                  800 / 1500,
                  curve: Cubic(.16, 1, .3, 1),
                ).transform(_entrance.value);
                return ClipRect(
                  clipper: _LogoRevealClipper(p),
                  child: Opacity(
                    opacity: p,
                    child: Transform.translate(
                      offset: Offset(-20 * (1 - p), 0),
                      child: child,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            _reveal(
              const Text(
                'Convenience at your fingertips',
                style: TextStyle(color: loginMuted, fontSize: 11),
              ),
              220,
              650,
              y: 5,
            ),
          ],
        ),
        Positioned(
          right: 0,
          top: 0,
          child: _reveal(
            SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                tooltip: 'Help',
                onPressed: () => _info(recovery: false),
                icon: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: const Color(0xFFE5E7EC)),
                  ),
                  child: const Icon(
                    Icons.help_outline_rounded,
                    color: loginMuted,
                    size: 20,
                  ),
                ),
              ),
            ),
            0,
            400,
            y: -5,
          ),
        ),
      ],
    ),
  );

  Widget _introduction() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _reveal(
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded, size: 12, color: loginMuted),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'SECURE RETAILER ACCESS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: loginMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
          200,
          750,
        ),
        const SizedBox(height: 7),
        _reveal(
          const Text(
            'Enter your 4-digit PIN to continue',
            textAlign: TextAlign.center,
            style: TextStyle(color: loginMuted, fontSize: 13),
          ),
          260,
          810,
        ),
      ],
    ),
  );

  Widget _indicators(ResponsiveLoginMetrics m) => TweenAnimationBuilder<double>(
    key: ValueKey(_errorSequence),
    tween: Tween(begin: 0, end: 1),
    duration: Duration(
      milliseconds: _reduceMotion || _errorSequence == 0 ? 0 : 300,
    ),
    builder: (context, t, child) {
      const offsets = [0.0, -6.0, 6.0, -4.0, 4.0, 0.0];
      final phase = t * 5;
      final segment = phase.floor().clamp(0, 4);
      final x =
          offsets[segment] +
          (offsets[segment + 1] - offsets[segment]) * (phase - segment);
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: m.keypadWidth),
          child: Transform.translate(
            offset: Offset(_errorSequence == 0 || _reduceMotion ? 0 : x, 0),
            child: AnimatedPinCardRow(
              pin: _pin,
              visible: _visible,
              onToggleVisibility: _loading ? null : _toggleVisibility,
              entrance: _entrance,
              reduceMotion: _reduceMotion,
              errorHighlighted: _errorSequence > 0 && t < 1,
            ),
          ),
        ),
      );
    },
  );

  Widget _keypad(ResponsiveLoginMetrics m) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: m.keypadWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (row) {
          final keys = row == 3
              ? ['Clear', '0', 'Backspace']
              : List.generate(3, (col) => '${row * 3 + col + 1}');
          return Padding(
            padding: EdgeInsets.only(bottom: row == 3 ? 0 : m.keyGap),
            child: _reveal(
              SizedBox(
                height: m.keyHeight,
                child: Row(
                  children: List.generate(
                    3,
                    (col) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: col == 0 ? 0 : 5,
                          right: col == 2 ? 0 : 5,
                        ),
                        child: TactilePinKey(
                          key: ValueKey('pin-key-${keys[col]}'),
                          label: keys[col],
                          icon: keys[col] == 'Backspace'
                              ? Icons.backspace_outlined
                              : null,
                          utility: row == 3 && col != 1,
                          enabled: !_loading,
                          reduceMotion: _reduceMotion,
                          onPressed: () => _input(keys[col]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              350 + row * 70,
              800 + row * 70,
              scale: .98,
            ),
          );
        }),
      ),
    ),
  );

  Widget _forgot() => _reveal(
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Having trouble signing in?',
              style: TextStyle(color: loginMuted, fontSize: 11),
            ),
            TextButton(
              onPressed: _loading ? null : () => _info(recovery: true),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Forgot PIN?',
                style: TextStyle(
                  color: loginRed,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    550,
    1000,
    y: 8,
  );

  void _showPromos() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SizedBox(
        height: 240,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ServicePromoCarousel(reduceMotion: _reduceMotion),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFFF8F9FB),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final m = ResponsiveLoginMetrics(
              constraints.maxWidth,
              constraints.maxHeight,
              MediaQuery.textScalerOf(context).scale(14) / 14,
            );
            Widget content = Padding(
              padding: EdgeInsets.symmetric(horizontal: m.padding),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: SizedBox(
                    height: m.scrollAlternative
                        ? m.minHeight
                        : constraints.maxHeight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _branding(m),
                        const SizedBox(height: 8),
                        _introduction(),
                        _indicators(m),
                        const SizedBox(height: 6),
                        _keypad(m),
                        _forgot(),
                        _reveal(
                          const SizedBox(
                            height: 12,
                            child: Center(
                              child: Divider(
                                height: 1,
                                thickness: 1,
                                color: Color(0xFFE2E5EA),
                              ),
                            ),
                          ),
                          600,
                          1000,
                          y: 0,
                        ),
                        _reveal(
                          SizedBox(
                            height: m.buttonHeight,
                            child: AnimatedLoginButton(
                              enabled: _pin.length == 4 && !_loading,
                              loading: _loading,
                              onPressed: _login,
                              reduceMotion: _reduceMotion,
                            ),
                          ),
                          650,
                          1150,
                          scale: .98,
                        ),
                        const SizedBox(height: 12),
                        if (m.showPromos)
                          Flexible(
                            fit: FlexFit.loose,
                            child: Align(
                              alignment: Alignment.topCenter,
                              heightFactor: 1,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 170,
                                ),
                                child: AnimatedBuilder(
                                  animation: _entrance,
                                  builder: (context, _) {
                                    final p = const Interval(
                                      800 / 1500,
                                      1400 / 1500,
                                      curve: Cubic(.16, 1, .3, 1),
                                    ).transform(_entrance.value);
                                    final art = const Interval(
                                      .6,
                                      1,
                                      curve: Curves.easeOutCubic,
                                    ).transform(_entrance.value);
                                    return Opacity(
                                      opacity: p,
                                      child: Transform.translate(
                                        offset: Offset(0, 12 * (1 - p)),
                                        child: ServicePromoCarousel(
                                          reduceMotion: _reduceMotion,
                                          entranceProgress: art,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: Center(
                              child: _reveal(
                                TextButton(
                                  onPressed: _showPromos,
                                  child: const Text(
                                    'Discover more with Top it Up',
                                    style: TextStyle(
                                      color: loginMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                800,
                                1400,
                              ),
                            ),
                          ),
                        _reveal(
                          const Padding(
                            padding: EdgeInsets.only(bottom: 5),
                            child: Text(
                              '© 2026 Top it Up. E&OE. All Rights Reserved.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF969DA7),
                                fontSize: 10,
                              ),
                            ),
                          ),
                          1050,
                          1500,
                          y: 0,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            if (m.scrollAlternative) {
              content = SingleChildScrollView(child: content);
            }
            return content;
          },
        ),
      ),
    ),
  );
}

class ResponsiveLoginMetrics {
  ResponsiveLoginMetrics(double width, double height, double textScale)
    : padding = width < 360 ? 20 : 24,
      headerHeight = (height >= 760 ? 82 : 76) * math.max(1, textScale),
      logoWidth = height >= 760 ? 190 : 160,
      keyHeight = height >= 760 ? 54 : 48,
      keyGap = height >= 760 ? 9 : 7,
      keypadWidth = width < 360 ? 260 : 290,
      buttonHeight = height >= 760 ? 52 : 48,
      showPromos = height >= 720 && textScale <= 1.15,
      scrollAlternative = height < 575 || textScale > 1.15,
      minHeight = math.max(660, 660 * textScale);
  final double padding,
      headerHeight,
      logoWidth,
      keyHeight,
      keyGap,
      keypadWidth,
      buttonHeight,
      minHeight;
  final bool showPromos, scrollAlternative;
}

class LoginEntranceAnimation extends StatelessWidget {
  const LoginEntranceAnimation({
    super.key,
    required this.controller,
    required this.start,
    required this.end,
    required this.child,
    this.offsetY = 12,
    this.initialScale = 1,
  });
  final Animation<double> controller;
  final int start, end;
  final Widget child;
  final double offsetY, initialScale;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    child: child,
    builder: (context, child) {
      final p = Interval(
        start / 1500,
        end / 1500,
        curve: const Cubic(.16, 1, .3, 1),
      ).transform(controller.value);
      return Opacity(
        opacity: p,
        child: Transform.translate(
          offset: Offset(0, offsetY * (1 - p)),
          child: Transform.scale(
            scale: initialScale + (1 - initialScale) * p,
            child: child,
          ),
        ),
      );
    },
  );
}

class _LogoRevealClipper extends CustomClipper<Rect> {
  const _LogoRevealClipper(this.progress);
  final double progress;
  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress, size.height);
  @override
  bool shouldReclip(covariant _LogoRevealClipper oldClipper) =>
      oldClipper.progress != progress;
}
