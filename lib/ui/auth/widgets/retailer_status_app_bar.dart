import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Shared terminal status bar and single source for client demo values.
class RetailerStatusAppBar extends StatefulWidget
    implements PreferredSizeWidget {
  static const clientDemo = RetailerStatusAppBar(
    terminalId: 'PTG-999',
    demo: true,
    standardBalance: 'R 8,450.00',
    billsBalance: 'R 2,175.50',
    commissionBalance: 'R 625.25',
    swipeBalance: 'R 1,890.00',
  );

  static const demoTerminalId = 'PTG-999';
  static const demoStandardBalance = 'R 8,450.00';
  static const demoBillsBalance = 'R 2,175.50';
  static const demoCommissionBalance = 'R 625.25';
  static const demoSwipeBalance = 'R 1,890.00';

  const RetailerStatusAppBar({
    super.key,
    this.terminalId,
    this.demo = false,
    this.standardBalance,
    this.billsBalance,
    this.commissionBalance,
    this.swipeBalance,
    this.online,
    this.wifiConnected,
    this.primarySignal,
    this.secondarySignal,
    this.batteryLevel,
    this.charging,
  });

  final String? terminalId;
  final bool demo;
  final String? standardBalance;
  final String? billsBalance;
  final String? commissionBalance;
  final String? swipeBalance;
  final bool? online;
  final bool? wifiConnected;
  final bool? primarySignal;
  final bool? secondarySignal;
  final int? batteryLevel;
  final bool? charging;

  @override
  Size get preferredSize => Size.fromHeight(
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS ? 82 : 64,
  );

  @override
  State<RetailerStatusAppBar> createState() => _RetailerStatusAppBarState();
}

class _RetailerStatusAppBarState extends State<RetailerStatusAppBar> {
  static const _graphite = Color(0xFF202327);
  static const _label = Color(0xFFC1C7CE);
  static const _mutedIcon = Color(0xFF87919B);
  static const _divider = Color(0x1FFFFFFF);
  DateTime _now = DateTime.now();
  String? _version;
  int? _batteryLevel;
  BatteryState? _batteryState;
  List<ConnectivityResult> _networks = const [];
  StreamSubscription<BatteryState>? _batterySubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    _loadDeviceStatus();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      networks,
    ) {
      if (mounted) setState(() => _networks = networks);
    });
    _batterySubscription = Battery().onBatteryStateChanged.listen((state) {
      if (mounted) setState(() => _batteryState = state);
      _loadBatteryLevel();
    });
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _version = info.version);
    } catch (_) {
      // Version remains unavailable until platform metadata can be read.
    }
  }

  Future<void> _loadDeviceStatus() async {
    try {
      _networks = await Connectivity().checkConnectivity();
    } catch (_) {
      _networks = const [];
    }
    try {
      _batteryState = await Battery().batteryState;
    } catch (_) {}
    await _loadBatteryLevel();
    if (mounted) setState(() {});
  }

  Future<void> _loadBatteryLevel() async {
    try {
      final level = await Battery().batteryLevel;
      if (mounted) setState(() => _batteryLevel = level);
    } catch (_) {}
  }

  @override
  void dispose() {
    _clock?.cancel();
    _batterySubscription?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  String _dateTime() {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = _now.day.toString().padLeft(2, '0');
    final year = (_now.year % 100).toString().padLeft(2, '0');
    final hour = _now.hour.toString().padLeft(2, '0');
    final minute = _now.minute.toString().padLeft(2, '0');
    return '$day ${months[_now.month - 1]} $year · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: _graphite,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    child: Column(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [_graphite, Color(0xFF2C3035)],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                10,
                !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS ? 23 : 5,
                10,
                4,
              ),
              child: Column(
                children: [
                  SizedBox(height: 15, child: _terminalRow()),
                  const SizedBox(height: 4),
                  const SizedBox(height: 1, child: ColoredBox(color: _divider)),
                  const SizedBox(height: 4),
                  Expanded(child: _balances()),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFB80020),
                  Color(0xFFE13C51),
                  Color(0xFFB80020),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _terminalRow() => Row(
    children: [
      Expanded(
        child: Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.online == true
                        ? const Color(0xFF56D9A7)
                        : _mutedIcon,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  widget.terminalId?.isNotEmpty == true
                      ? widget.terminalId!
                      : 'TERM —',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .4,
                    color: Colors.white,
                  ),
                ),
                if (widget.demo) ...[
                  const SizedBox(width: 5),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1DFB4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      child: Text(
                        'DEMO',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF71501C),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 5),
                Text(
                  _version == null ? 'v—' : 'v$_version',
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFB7BEC7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 4),
      Text(
        _dateTime(),
        maxLines: 1,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w500,
          color: Color(0xFFD4D9DF),
        ),
      ),
      const SizedBox(width: 7),
      _connectivity(),
    ],
  );

  Widget _connectivity() {
    final wifiConnected = _networks.contains(ConnectivityResult.wifi);
    final mobileConnected = _networks.contains(ConnectivityResult.mobile);
    final isCharging =
        _batteryState == BatteryState.charging ||
        _batteryState == BatteryState.full;
    final batteryIcon = _batteryLevel == null
        ? Icons.battery_unknown_rounded
        : isCharging
        ? Icons.battery_charging_full_rounded
        : _batteryLevel! >= 75
        ? Icons.battery_full_rounded
        : _batteryLevel! >= 35
        ? Icons.battery_3_bar_rounded
        : Icons.battery_1_bar_rounded;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _statusIcon(
          wifiConnected ? Icons.wifi_rounded : Icons.wifi_off_rounded,
          wifiConnected,
        ),
        const SizedBox(width: 4),
        _statusIcon(
          mobileConnected
              ? Icons.signal_cellular_4_bar_rounded
              : Icons.signal_cellular_off_rounded,
          mobileConnected,
        ),
        const SizedBox(width: 4),
        Icon(
          batteryIcon,
          size: 16,
          color: isCharging
              ? const Color(0xFF71D9AD)
              : _batteryLevel == null
              ? _mutedIcon
              : const Color(0xFFE8ECF0),
        ),
      ],
    );
  }

  Widget _statusIcon(IconData icon, bool? active) => Icon(
    icon,
    size: 12,
    color: active == true ? const Color(0xFFE8ECF0) : _mutedIcon,
  );

  Widget _balances() {
    final entries = <(String, String?, Color)>[
      ('Standard', widget.standardBalance, Colors.white),
      ('Bills', widget.billsBalance, Colors.white),
      ('Commission', widget.commissionBalance, const Color(0xFF86E5BD)),
      ('Swipe', widget.swipeBalance, Colors.white),
    ];
    return Row(
      children: [
        for (var index = 0; index < entries.length; index++) ...[
          if (index > 0)
            const SizedBox(
              width: 1,
              height: 28,
              child: ColoredBox(color: _divider),
            ),
          Expanded(
            child: _balance(
              entries[index].$1,
              entries[index].$2,
              entries[index].$3,
            ),
          ),
        ],
      ],
    );
  }

  Widget _balance(String label, String? amount, Color color) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SizedBox(
        height: 11,
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              fontSize: 10,
              height: 1.1,
              fontWeight: FontWeight.w500,
              color: _label,
            ),
          ),
        ),
      ),
      const SizedBox(height: 3),
      SizedBox(
        height: 14,
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            amount?.isNotEmpty == true ? amount! : 'R —',
            maxLines: 1,
            style: TextStyle(
              fontSize: 11,
              height: 1.15,
              fontWeight: FontWeight.w700,
              letterSpacing: -.1,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: amount == null ? _label : color,
            ),
          ),
        ),
      ),
    ],
  );
}
