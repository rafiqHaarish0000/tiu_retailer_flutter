import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../dashboard/screens/dashboard_screen.dart';
import '../../navigation/app_routes.dart';
import 'credential_login_screen.dart';
import '../widgets/pin_controls.dart';
import '../widgets/premium_pin_cards.dart';
import '../widgets/retailer_status_app_bar.dart';
import '../widgets/service_promo_carousel.dart';
import '../widgets/two_factor_verification_dialog.dart';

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
      duration: const Duration(milliseconds: 1000),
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
      if (!kDebugMode) {
        _showMessage('PIN sign-in is not available yet.');
        return;
      }
      setState(() => _loading = true);
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;
      if (_pin != '1234') {
        setState(() {
          _loading = false;
          _pin = '';
          _errorSequence++;
        });
        _showMessage('Incorrect PIN. Please try again.');
        return;
      }
      setState(() {
        _loading = false;
        _pin = '';
      });
      final verified = await TwoFactorVerificationDialog.showDemo(context);
      if (!mounted ||
          verified != true ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      Navigator.of(context).pushReplacement(
        CircularRevealPageRoute<void>(
          context: context,
          duration: const Duration(milliseconds: 750),
          builder: (_) => const DashboardScreen(),
        ),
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
        CircularRevealPageRoute<void>(
          context: context,
          duration: const Duration(milliseconds: 750),
          builder: (_) => const DashboardScreen(),
        ),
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
      isScrollControlled: true,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 380),
        reverseDuration: Duration(milliseconds: 300),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              if (recovery)
                const Text(
                  'Contact our support team to recover your retailer PIN.',
                  style: TextStyle(color: loginMuted, height: 1.5),
                )
              else ...[
                const Text(
                  'Choose how you would like to reach us.',
                  style: TextStyle(color: loginMuted, height: 1.5),
                ),
                const SizedBox(height: 16),
                _LoginSupportOption(
                  icon: Icons.call_outlined,
                  title: 'Call support',
                  color: const Color(0xFF2D6B9F),
                  background: const Color(0xFFEAF3FB),
                  onTap: () => _openSupportUri(Uri(scheme: 'tel', path: '')),
                ),
                const SizedBox(height: 8),
                _LoginSupportOption(
                  icon: Icons.chat_outlined,
                  title: 'WhatsApp support',
                  color: const Color(0xFF14876C),
                  background: const Color(0xFFE6F7EF),
                  onTap: () => _openSupportUri(Uri.parse('https://wa.me/')),
                ),
                const SizedBox(height: 8),
                _LoginSupportOption(
                  icon: Icons.email_outlined,
                  title: 'Email support',
                  color: loginRed,
                  background: const Color(0xFFFCEBED),
                  onTap: () => _openSupportUri(Uri(scheme: 'mailto')),
                ),
                const SizedBox(height: 8),
                _LoginSupportOption(
                  icon: Icons.sms_outlined,
                  title: 'Message support',
                  color: const Color(0xFF7157B8),
                  background: const Color(0xFFF0EDFA),
                  onTap: () => _openSupportUri(Uri(scheme: 'sms')),
                ),
              ],
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSupportUri(Uri uri) async {
    if (uri.path.isEmpty || uri.scheme == 'mailto') {
      _showMessage('Support contact details will be added soon.');
      return;
    }
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      _showMessage('Unable to open the support app.');
    }
  }

  Widget _reveal(
    Widget child,
    int start,
    int end, {
    double y = 12,
    double scale = 1,
  }) => AnimatedBuilder(
    animation: _entrance,
    child: child,
    builder: (context, child) {
      final progress = _reduceMotion
          ? 1.0
          : Interval(
              start / 1500,
              end / 1500,
              curve: const Cubic(.22, 1, .36, 1),
            ).transform(_entrance.value);
      return Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, y * (1 - progress)),
          child: Transform.scale(
            scale: scale + (1 - scale) * progress,
            child: child,
          ),
        ),
      );
    },
  );

  Widget _branding(ResponsiveLoginMetrics m) => Stack(
    alignment: Alignment.topCenter,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: _reveal(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/topitup_logo.png',
                width: m.logoWidth,
                height: m.logoWidth * 68 / 311,
                fit: BoxFit.contain,
                semanticLabel: 'Top it Up',
              ),
              const SizedBox(height: 8),
              const Text(
                'Convenience at your fingertips',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: loginMuted,
                  fontSize: 11,
                  height: 1.4,
                  letterSpacing: .3,
                ),
              ),
            ],
          ),
          0,
          900,
          y: 14,
          scale: .97,
        ),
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .75),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LoginPalette.border),
                ),
                child: const Icon(
                  Icons.help_outline_rounded,
                  color: loginMuted,
                  size: 20,
                ),
              ),
            ),
          ),
          60,
          660,
        ),
      ),
    ],
  );

  Widget _introduction() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _reveal(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: LoginPalette.labelBackground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 12,
                color: LoginPalette.labelText,
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'SECURE RETAILER ACCESS',
                  style: TextStyle(
                    color: LoginPalette.labelText,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.05,
                  ),
                ),
              ),
            ],
          ),
        ),
        105,
        855,
      ),
    ],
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
              style: TextStyle(color: loginMuted, fontSize: 11, height: 1.2),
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
    450,
    1050,
    y: 8,
  );

  Widget _authenticationCard(ResponsiveLoginMetrics m) => _reveal(
    Container(
      padding: EdgeInsets.all(m.cardPadding),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: LoginPalette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0838212A),
            blurRadius: 30,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Enter your PIN',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: loginInk,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: m.tight ? 7 : 12),
          _indicators(m),
          SizedBox(height: m.tight ? 8 : 14),
          _keypad(m),
          SizedBox(height: m.tight ? 5 : 10),
          _forgot(),
          SizedBox(height: m.tight ? 5 : 10),
          _reveal(
            SizedBox(
              height: 52,
              child: AnimatedLoginButton(
                enabled: _pin.length == 4 && !_loading,
                loading: _loading,
                onPressed: _login,
                reduceMotion: _reduceMotion,
              ),
            ),
            510,
            1185,
            scale: .98,
          ),
        ],
      ),
    ),
    270,
    1170,
    y: 18,
    scale: .97,
  );

  @override
  Widget build(BuildContext context) {
    if (widget.authenticate == null) return const CredentialLoginScreen();
    final baseTheme = Theme.of(context);
    return Theme(
      data: baseTheme.copyWith(
        textTheme: baseTheme.textTheme.apply(fontFamily: 'PlusJakartaSans'),
        primaryTextTheme: baseTheme.primaryTextTheme.apply(
          fontFamily: 'PlusJakartaSans',
        ),
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFF202327),
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: LoginPalette.background,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: LoginPalette.background,
          appBar: kDebugMode && widget.authenticate == null
              ? RetailerStatusAppBar.clientDemo
              : const RetailerStatusAppBar(),
          body: Stack(
            fit: StackFit.expand,
            children: [
              const LoginAmbientBackground(),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final m = ResponsiveLoginMetrics(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    final largeText =
                        MediaQuery.textScalerOf(context).scale(1) > 1.2;
                    final content = SizedBox(
                      width: m.contentWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _branding(m),
                          SizedBox(height: m.sectionGap),
                          _introduction(),
                          SizedBox(height: m.sectionGap),
                          _authenticationCard(m),
                          if (m.showPromo && !largeText) ...[
                            SizedBox(height: m.promoTopGap),
                            _reveal(
                              SizedBox(
                                height: m.promoHeight,
                                child: ServicePromoCarousel(
                                  reduceMotion: _reduceMotion,
                                ),
                              ),
                              570,
                              1395,
                              y: 16,
                              scale: .98,
                            ),
                            if (m.showFooter) ...[
                              const SizedBox(height: 4),
                              _reveal(
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.lock_outline_rounded,
                                      size: 12,
                                      color: LoginPalette.muted,
                                    ),
                                    SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        'Sign in with your retailer PIN',
                                        style: TextStyle(
                                          color: LoginPalette.muted,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                660,
                                1260,
                              ),
                            ],
                          ],
                        ],
                      ),
                    );
                    final padding = EdgeInsets.fromLTRB(
                      20,
                      m.outerTopPadding,
                      20,
                      m.outerBottomPadding,
                    );
                    final needsScroll = m.needsScroll || largeText;
                    if (needsScroll) {
                      return SingleChildScrollView(
                        child: Padding(
                          padding: padding,
                          child: Center(child: content),
                        ),
                      );
                    }
                    return Padding(
                      padding: padding,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: content,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginSupportOption extends StatelessWidget {
  const _LoginSupportOption({
    required this.icon,
    required this.title,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFD9DFE7)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: loginInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: loginMuted),
          ],
        ),
      ),
    ),
  );
}

class ResponsiveLoginMetrics {
  ResponsiveLoginMetrics(double width, double height)
    : contentWidth = (width - 40).clamp(0.0, 420.0),
      logoWidth = height < 740
          ? 115
          : height < 850
          ? 130
          : 170,
      sectionGap = height < 740
          ? 4
          : height < 850
          ? 6
          : 14,
      cardPadding = height < 850 ? 12 : 18,
      promoHeight = height < 680
          ? 88
          : height < 710
          ? 118
          : height < 850
          ? 142
          : 160,
      promoTopGap = height < 740 ? 10 : 18,
      keyHeight = height < 850 ? 48 : 50,
      keyGap = height < 850 ? 5 : 8,
      outerTopPadding = height < 740 ? 6 : 12,
      outerBottomPadding = height < 850 ? 4 : 12,
      needsScroll = height < 650,
      showPromo = height >= 650,
      showFooter = height >= 850,
      tight = height < 740;
  final double logoWidth,
      contentWidth,
      sectionGap,
      cardPadding,
      promoHeight,
      promoTopGap;
  final double keyHeight, keyGap, outerTopPadding, outerBottomPadding;
  final bool needsScroll, showPromo, showFooter, tight;
  final double keypadWidth = 420;
}

class LoginAmbientBackground extends StatelessWidget {
  const LoginAmbientBackground({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: LoginPalette.background,
      gradient: RadialGradient(
        center: Alignment(0, -.85),
        radius: .65,
        colors: [Color(0x50F7DCE1), Color(0x00F7DCE1)],
      ),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-1, .65),
          radius: .6,
          colors: [Color(0x50F3E5DD), Color(0x00F3E5DD)],
        ),
      ),
    ),
  );
}
