part of '../screens/dashboard_screen.dart';

/// Stable visual fixture for debug builds. No account data is fabricated in release.
class _DashboardDemoBalances {
  _DashboardDemoBalances()
    : amounts = List.generate(8, (_) => 100 + _random.nextInt(900000) / 100);

  static final _random = math.Random();
  final List<double> amounts;

  String operator [](int index) {
    final value = amounts[index].toStringAsFixed(2).split('.');
    final whole = value.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    return 'R $whole.${value.last}';
  }
}
