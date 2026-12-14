part of '../screens/dashboard_screen.dart';

class _StoreDetailsDialog extends StatelessWidget {
  const _StoreDetailsDialog();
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
                  'Store details',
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
          const SizedBox(height: 12),
          const _StoreDetailField(
            label: 'Trading entity',
            value: 'Demo Test Account',
          ),
          const SizedBox(height: 9),
          const _StoreDetailField(label: 'Account number', value: 'PTG999'),
          const SizedBox(height: 9),
          const _StoreDetailField(
            label: 'Physical address',
            value: 'address1, address1, Cape Town, Cape Town',
          ),
          const SizedBox(height: 9),
          const _StoreDetailField(label: 'Stores in group', value: '1 store'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF202938),
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Done'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final dashboard = context
                  .findAncestorStateOfType<_DashboardScreenState>();
              dashboard?._showLogoutConfirmation(dashboard.context);
            },
            child: const Text('Log out', style: TextStyle(color: _dashRed)),
          ),
        ],
      ),
    ),
  );
}

class _StoreDetailField extends StatelessWidget {
  const _StoreDetailField({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xFFF3F5F8),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF566476), fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: _dashInk,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
