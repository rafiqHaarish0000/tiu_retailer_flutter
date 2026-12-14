part of '../screens/dashboard_screen.dart';

class _DashboardContactFab extends StatelessWidget {
  const _DashboardContactFab();
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Help & support',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _dashInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Choose how you would like to reach us.',
                    style: TextStyle(color: _dashMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  const _SupportOption(
                    icon: Icons.phone_in_talk_outlined,
                    title: 'Call support',
                    color: Color(0xFF2D6B9F),
                    background: Color(0xFFEAF3FB),
                  ),
                  const SizedBox(height: 9),
                  const _SupportOption(
                    icon: Icons.forum_outlined,
                    title: 'Live chat',
                    color: Color(0xFF14876C),
                    background: Color(0xFFE6F7EF),
                  ),
                  const SizedBox(height: 9),
                  const _SupportOption(
                    icon: Icons.alternate_email_rounded,
                    title: 'Email support',
                    color: _dashRed,
                    background: Color(0xFFFCEBED),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF202938),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF20242C),
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E000000),
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: const Icon(
          Icons.headset_mic_outlined,
          color: Colors.white,
          size: 22,
        ),
      ),
    ),
  );
}

class _SupportOption extends StatelessWidget {
  const _SupportOption({
    required this.icon,
    required this.title,
    required this.color,
    required this.background,
  });
  final IconData icon;
  final String title;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFD9DFE7)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 23),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _dashInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Not configured yet',
                style: TextStyle(color: _dashMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.chevron_right_rounded,
          color: Color(0xFF9AA4B2),
          size: 18,
        ),
      ],
    ),
  );
}

extension _DashboardChrome on _DashboardScreenState {
  Widget _buildTabComingSoon(String title) => Center(
    child: Text(
      '$title\nComing Soon',
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: _dashInk,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
  String _tabTitle(int index) => switch (index) {
    1 => 'Pay',
    2 => 'Order',
    3 => 'Balance',
    4 => 'Account',
    _ => 'Home',
  };

  Widget _buildHeader(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 9),
    color: const Color(0xFFF3F4F6),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _dashRed,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: const Text(
            'Top\nit Up',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              height: .85,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                _showStoreDetails(context);
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFD7DEE7)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEBED),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.storefront_outlined,
                        color: _dashRed,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current store',
                            style: TextStyle(
                              color: _dashMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Demo Test Account',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _dashInk,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F3F6),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: AnimatedRotation(
                        turns: _storeSheetOpen ? .5 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF354152),
                          size: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No notifications available.')),
            ),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFDCE1E8)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: Color(0xFF354152),
                size: 18,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _showStoreDetails(BuildContext context) async {
    if (_storeSheetOpen) return;
    _setStoreSheetOpen(true);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _StoreDetailsDialog(),
    );
    if (mounted) _setStoreSheetOpen(false);
  }

  void _showLogoutConfirmation(BuildContext context) => showDialog<void>(
    context: context,
    barrierColor: const Color(0x990D1220),
    builder: (context) => const _LogoutConfirmationDialog(),
  );

  Widget _buildBottomNavigationBar() {
    const labels = ['Home', 'Pay', 'Order', 'Voucher', 'Users'];
    const icons = [
      Icons.home_outlined,
      Icons.credit_card_outlined,
      Icons.local_shipping_outlined,
      Icons.confirmation_number_outlined,
      Icons.groups_outlined,
    ];
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 100,
        child: Stack(
          children: [
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              height: 70,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(color: const Color(0xBBD0D9E4)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x220E1B31),
                      blurRadius: 20,
                      offset: Offset(0, -3),
                    ),
                    BoxShadow(
                      color: Color(0x12C71926),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: BackdropFilter(
                    key: const ValueKey('nav-glass-panel'),
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xE8FFFFFF), Color(0xD8F4F6F9)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 88,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: List.generate(5, (index) {
                    final selected =
                        _selectedTab == index && _activeService == null;
                    return Expanded(
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          if (index == 3) {
                            final voucher = _DashboardScreenState._services
                                .firstWhere(
                                  (service) =>
                                      service.title == 'Top It Up Voucher',
                                );
                            _openServiceEntry(voucher);
                            return;
                          }
                          if (index == 4) {
                            final users = _DashboardScreenState._services
                                .firstWhere(
                                  (service) => service.title == 'POS Users',
                                );
                            _openServiceEntry(users);
                            return;
                          }
                          _selectBottomTab(index);
                        },
                        child: SizedBox(
                          height: 88,
                          child: Column(
                            children: [
                              if (index == 2)
                                AnimatedScale(
                                  scale: selected ? 1.04 : 1.0,
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutBack,
                                  child: AnimatedSlide(
                                    offset: selected
                                        ? const Offset(0, -0.035)
                                        : Offset.zero,
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOutCubic,
                                    child: Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 4,
                                        ),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFFC71028),
                                            Color(0xFFEF790A),
                                          ],
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x2EC71926),
                                            blurRadius: 13,
                                            offset: Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.local_shipping_outlined,
                                        color: Colors.white,
                                        size: 33,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Padding(
                                  padding: const EdgeInsets.only(top: 30),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 260),
                                    curve: const Cubic(.16, 1, .3, 1),
                                    width: 40,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? const Color(0xFFFCEBED)
                                          : const Color(0x8CF0F2F5),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: AnimatedScale(
                                      scale: selected ? 1.12 : 1.0,
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      curve: Curves.easeOutBack,
                                      child: AnimatedSlide(
                                        offset: selected
                                            ? const Offset(0, -0.04)
                                            : Offset.zero,
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        child: Icon(
                                          icons[index],
                                          color: selected
                                              ? const Color(0xFFD10D25)
                                              : const Color(0xFF526176),
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              SizedBox(height: index == 2 ? 4 : 6),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                style: TextStyle(
                                  color: selected && index != 2
                                      ? const Color(0xFFD10D25)
                                      : const Color(0xFF526176),
                                  fontSize: selected ? 10.5 : 10,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                                child: Text(labels[index], maxLines: 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
