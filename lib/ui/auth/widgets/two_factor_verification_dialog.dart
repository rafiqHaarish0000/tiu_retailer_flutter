import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pin_controls.dart';

/// Visual development challenge. Production must supply a server challenge and
/// verify it on the server before navigating to the dashboard.
class TwoFactorVerificationDialog extends StatefulWidget {
  const TwoFactorVerificationDialog({super.key});

  static Future<bool?> showDemo(BuildContext context) async {
    assert(kDebugMode);
    final route = RawDialogRoute<bool>(
      barrierDismissible: false,
      barrierLabel: 'Two-factor verification',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 900),
      pageBuilder: (context, animation, secondaryAnimation) =>
          const TwoFactorVerificationDialog(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final background = CurvedAnimation(
          parent: animation,
          curve: const Interval(0, .39, curve: Curves.easeOutCubic),
        );
        final modal = CurvedAnimation(
          parent: animation,
          curve: const Interval(0, .56, curve: Cubic(.16, 1, .3, 1)),
        );
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) => Stack(
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 5 * background.value,
                    sigmaY: 5 * background.value,
                  ),
                  child: ColoredBox(
                    color: const Color(
                      0xFF17202E,
                    ).withValues(alpha: .4 * background.value),
                  ),
                ),
              ),
              Opacity(
                opacity: modal.value,
                child: Transform.translate(
                  offset: Offset(0, 24 * (1 - modal.value)),
                  child: Transform.scale(
                    scale: .94 + .06 * modal.value,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    final verified = await Navigator.of(
      context,
      rootNavigator: true,
    ).push(route);
    if (verified == true) await route.completed;
    return verified;
  }

  @override
  State<TwoFactorVerificationDialog> createState() =>
      _TwoFactorVerificationDialogState();
}

class _TwoFactorVerificationDialogState
    extends State<TwoFactorVerificationDialog>
    with SingleTickerProviderStateMixin {
  String _code = '';
  bool _loading = false;
  bool _success = false;
  String? _error;
  DateTime _resendAt = DateTime.now().add(const Duration(seconds: 30));
  Timer? _ticker;
  Timer? _successTimer;
  late final AnimationController _check = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_success) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _successTimer?.cancel();
    _check.dispose();
    _code = '';
    super.dispose();
  }

  void _input(String value) {
    if (_loading || _success) return;
    final next = switch (value) {
      'Clear' => '',
      'Backspace' => _code.isEmpty ? '' : _code.substring(0, _code.length - 1),
      _ => _code.length < 6 ? '$_code$value' : _code,
    };
    if (next == _code) return;
    HapticFeedback.selectionClick();
    setState(() {
      _code = next;
      _error = null;
    });
  }

  Future<void> _verify() async {
    if (_code.length != 6 || _loading) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;
    if (_code != '567890') {
      HapticFeedback.lightImpact();
      setState(() {
        _loading = false;
        _code = '';
        _error = 'Incorrect code. Please try again.';
      });
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _loading = false;
      _code = '';
      _success = true;
    });
    _check.forward();
    _successTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) Navigator.of(context).pop(true);
    });
  }

  void _resend() {
    if (_loading || DateTime.now().isBefore(_resendAt)) return;
    setState(() {
      _code = '';
      _error = 'New verification code sent.';
      _resendAt = DateTime.now().add(const Duration(seconds: 30));
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SafeArea(
      child: Center(
        child: LayoutBuilder(
          builder: (context, limits) {
            final compact = limits.maxHeight < 700;
            final margin = compact ? 12.0 : 18.0;
            return Material(
              color: Colors.transparent,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: margin, vertical: 8),
                constraints: BoxConstraints(
                  maxWidth: 400,
                  maxHeight: limits.maxHeight - 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x30111827),
                      blurRadius: 40,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        compact ? 16 : 20,
                        12,
                        compact ? 16 : 20,
                        compact ? 16 : 20,
                      ),
                      child: AnimatedSize(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        child: _success
                            ? _successContent()
                            : _verificationContent(compact, reduceMotion),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _verificationContent(bool compact, bool reduceMotion) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Align(
        alignment: Alignment.topRight,
        child: SizedBox(
          width: 48,
          height: 40,
          child: IconButton(
            tooltip: 'Close verification',
            onPressed: _loading ? null : () => Navigator.of(context).pop(false),
            icon: const Icon(Icons.close_rounded, size: 20, color: loginMuted),
          ),
        ),
      ),
      Container(
        width: compact ? 58 : 72,
        height: compact ? 58 : 72,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F0),
          borderRadius: BorderRadius.circular(23),
        ),
        child: Center(
          child: Container(
            width: compact ? 39 : 48,
            height: compact ? 43 : 52,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFEF6668), Color(0xFFBD1424)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
        ),
      ),
      SizedBox(height: compact ? 9 : 13),
      const Text(
        'TWO-FACTOR AUTHENTICATION',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: loginRed,
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        "Verify it's you.",
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: loginInk,
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'One more step to keep your\nretailer account protected.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, height: 1.4, color: loginMuted),
      ),
      SizedBox(height: compact ? 10 : 14),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F6F8),
          border: Border.all(color: const Color(0xFFECEEF1)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.phone_iphone_outlined, size: 16, color: loginMuted),
            SizedBox(width: 6),
            Text(
              'Demo verification code',
              style: TextStyle(fontSize: 11, color: Color(0xFF616B78)),
            ),
          ],
        ),
      ),
      SizedBox(height: compact ? 12 : 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'VERIFICATION CODE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF747D89),
            ),
          ),
          Text(
            '${_code.length} of 6',
            style: const TextStyle(fontSize: 10, color: Color(0xFF747D89)),
          ),
        ],
      ),
      const SizedBox(height: 7),
      Row(
        children: List.generate(6, (index) {
          final filled = index < _code.length;
          final active = index == _code.length;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == 5 ? 0 : 6),
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 190),
                height: compact ? 42 : 48,
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFFFF5F5)
                      : filled
                      ? Colors.white
                      : const Color(0xFFF8F9FB),
                  border: Border.all(
                    color: active
                        ? loginRed
                        : filled
                        ? const Color(0xFFE4B5B9)
                        : const Color(0xFFDCE0E6),
                    width: active ? 1.5 : 1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: filled
                      ? Text(
                          _code[index],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: loginInk,
                          ),
                        )
                      : active
                      ? Container(width: 2, height: 20, color: loginRed)
                      : Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD4D8DF),
                            shape: BoxShape.circle,
                          ),
                        ),
                ),
              ),
            ),
          );
        }),
      ),
      SizedBox(
        height: 18,
        child: Center(
          child: Text(
            _error ?? '',
            style: TextStyle(
              fontSize: 11,
              color: _error == 'New verification code sent.'
                  ? const Color(0xFF22845B)
                  : loginRed,
            ),
          ),
        ),
      ),
      _keypad(compact, reduceMotion),
      SizedBox(height: compact ? 10 : 14),
      _gradientButton(
        enabled: _code.length == 6 && !_loading,
        onTap: _verify,
        child: _loading
            ? const Row(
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
                  Text('Verifying...'),
                ],
              )
            : const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Verify & continue'),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
      ),
      const SizedBox(height: 9),
      _resendRow(),
      const SizedBox(height: 9),
      const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline_rounded, size: 13, color: Color(0xFF9CA3AF)),
          SizedBox(width: 5),
          Text(
            'Your account. Your security.',
            style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    ],
  );

  Widget _keypad(bool compact, bool reduceMotion) => Column(
    children: List.generate(
      4,
      (row) => Padding(
        padding: EdgeInsets.only(bottom: row == 3 ? 0 : 7),
        child: SizedBox(
          height: compact ? 43 : 47,
          child: Row(
            children: List.generate(3, (col) {
              final label = row == 3
                  ? ['Clear', '0', 'Backspace'][col]
                  : '${row * 3 + col + 1}';
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: col == 2 ? 0 : 8),
                  child: TactilePinKey(
                    key: ValueKey('verification-key-$label'),
                    label: label,
                    icon: label == 'Backspace'
                        ? Icons.backspace_outlined
                        : null,
                    utility: row == 3 && col != 1,
                    enabled: !_loading,
                    reduceMotion: reduceMotion,
                    onPressed: () => _input(label),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    ),
  );

  Widget _resendRow() {
    final remaining = _resendAt.difference(DateTime.now()).inSeconds + 1;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        const Text(
          "Didn't receive the code? ",
          style: TextStyle(fontSize: 11, color: loginMuted),
        ),
        if (remaining > 0)
          Text(
            'Resend in 00:${remaining.toString().padLeft(2, '0')}',
            style: const TextStyle(fontSize: 11, color: loginMuted),
          )
        else
          GestureDetector(
            onTap: _resend,
            child: const Text(
              'Resend code',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: loginRed,
              ),
            ),
          ),
      ],
    );
  }

  Widget _successContent() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox(height: 16),
      AnimatedBuilder(
        animation: _check,
        builder: (context, child) => SizedBox(
          width: 104,
          height: 104,
          child: Center(
            child: Transform.scale(
              scale: .65 + .35 * Curves.easeOutBack.transform(_check.value),
              child: Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F6EE),
                  shape: BoxShape.circle,
                ),
                child: CustomPaint(
                  painter: _CheckPainter((_check.value - .25).clamp(0, 1)),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      const Text(
        'VERIFICATION COMPLETE',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: Color(0xFF22845B),
        ),
      ),
      const SizedBox(height: 7),
      const Text(
        "You're verified!",
        style: TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w800,
          color: loginInk,
        ),
      ),
      const SizedBox(height: 9),
      const Text(
        "Your identity has been confirmed.\nYou're ready to get back to business.",
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, height: 1.6, color: loginMuted),
      ),
      const SizedBox(height: 22),
      const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline_rounded, size: 13, color: Color(0xFF9CA3AF)),
          SizedBox(width: 5),
          Text(
            'Secure access confirmed',
            style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
      const SizedBox(height: 10),
    ],
  );

  Widget _gradientButton({
    required bool enabled,
    required VoidCallback onTap,
    required Widget child,
  }) => AnimatedOpacity(
    opacity: enabled ? 1 : .45,
    duration: const Duration(milliseconds: 220),
    child: Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: loginButtonColor,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: Center(
            child: FittedBox(
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                child: IconTheme(
                  data: const IconThemeData(color: Colors.white),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .25, size.height * .51)
      ..lineTo(size.width * .43, size.height * .67)
      ..lineTo(size.width * .76, size.height * .32);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = const Color(0xFF22845B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
