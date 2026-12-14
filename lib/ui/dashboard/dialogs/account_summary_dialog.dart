part of '../screens/dashboard_screen.dart';

class _AccountSummaryDialog extends StatelessWidget {
  const _AccountSummaryDialog({
    required this.balanceVisible,
    required this.demoBalances,
  });
  final bool balanceVisible;
  final _DashboardDemoBalances? demoBalances;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Account summary',
                  style: TextStyle(
                    color: _dashInk,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                colors: [Color(0xFFA90F25), Color(0xFFE96913)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AVAILABLE BALANCE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  balanceVisible ? (demoBalances?[0] ?? 'R —') : 'R ••••••',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Standard account · PTG999',
                  style: TextStyle(color: Color(0xFFFFE6E7), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final (index, label) in [
            'Standard wallet',
            'Bills wallet',
            'Credit limit',
            'Commission wallet',
            'Swipe wallet',
            'Loyalty wallet',
            'Total due',
          ].indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: _dashInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    balanceVisible
                        ? (demoBalances?[index + 1] ?? 'R —')
                        : 'R ••••••',
                    style: const TextStyle(color: _dashMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF202938),
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
  );
}
