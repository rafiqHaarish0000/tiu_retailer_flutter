part of '../../dashboard/screens/dashboard_screen.dart';

const _dashInk = Color(0xFF20242C);
const _dashMuted = Color(0xFF596575);
const _dashRed = Color(0xFFC71926);

class _HomeScreen extends StatefulWidget {
  const _HomeScreen({
    required this.services,
    required this.onServiceTap,
    required this.scrollController,
    required this.balanceVisible,
    required this.demoBalances,
    required this.onBalanceVisibilityChanged,
  });
  final List<_Service> services;
  final ValueChanged<_Service> onServiceTap;
  final ScrollController scrollController;
  final bool balanceVisible;
  final _DashboardDemoBalances? demoBalances;
  final ValueChanged<bool> onBalanceVisibilityChanged;
  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _serviceListController = ScrollController();
  final PageController _promoController = PageController();
  final PageController _supplyController = PageController();
  String _category = 'All';
  int _promoIndex = 0;
  int _supplyIndex = 0;
  bool _balanceCardFlipped = false;
  bool _closingVisible = false;
  late final Timer _promoTimer;
  Set<String> _favourites = {
    'Transfer to Wallet',
    'Transfer to Stores',
    'Wholesaler Payments',
    'Account Payments',
  };

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    widget.scrollController.addListener(_updateClosingVisibility);
    _loadFavourites();
    _promoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_promoController.hasClients) return;
      final next = (_promoIndex + 1) % 3;
      _promoController.animateToPage(
        next,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _updateClosingVisibility() {
    if (!widget.scrollController.hasClients) return;
    final visible = widget.scrollController.position.extentAfter < 220;
    if (visible != _closingVisible && mounted) {
      setState(() => _closingVisible = visible);
    }
  }

  void _showContactOptions() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contact Top it Up',
              style: TextStyle(
                color: _dashInk,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'We’re here to help your business keep moving.',
              style: TextStyle(color: _dashMuted, fontSize: 13),
            ),
            const SizedBox(height: 16),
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
          ],
        ),
      ),
    ),
  );

  Future<void> _loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('dashboard_favourites');
    if (saved != null && mounted) setState(() => _favourites = saved.toSet());
  }

  void _toggleFavourite(_Service service) {
    if (service.disabled) return;
    if (!_favourites.contains(service.title) && _favourites.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose up to four quick actions.')),
      );
      return;
    }
    HapticFeedback.selectionClick();
    setState(
      () => _favourites.contains(service.title)
          ? _favourites.remove(service.title)
          : _favourites.add(service.title),
    );
    SharedPreferences.getInstance().then(
      (prefs) =>
          prefs.setStringList('dashboard_favourites', _favourites.toList()),
    );
  }

  @override
  void dispose() {
    _promoTimer.cancel();
    widget.scrollController.removeListener(_updateClosingVisibility);
    _search.dispose();
    _serviceListController.dispose();
    _promoController.dispose();
    _supplyController.dispose();
    super.dispose();
  }

  String _categoryFor(_Service service) {
    final name = service.title.toLowerCase();
    if (name.contains('voucher')) return 'Vouchers';
    if (name.contains('transfer') ||
        name.contains('payment') ||
        name.contains('supplier') ||
        name.contains('order')) {
      return 'Payments';
    }
    if (name.contains('report') ||
        name.contains('transaction') ||
        name.contains('commission') ||
        name.contains('deposit')) {
      return 'Reports';
    }
    return 'Account';
  }

  List<_Service> get _visibleServices {
    final query = _search.text.trim().toLowerCase();
    final found = widget.services
        .where(
          (s) =>
              (_category == 'All' ||
                  (_category == 'Favourites'
                      ? _favourites.contains(s.title)
                      : _categoryFor(s) == _category)) &&
              (query.isEmpty ||
                  '${s.title} ${s.subtitle} ${_categoryFor(s)}'
                      .toLowerCase()
                      .contains(query)),
        )
        .toList();
    const first = [
      'Transfer to Wallet',
      'Transfer to Stores',
      'Wholesaler Payments',
      'Account Payments',
      'Top It Up Voucher',
      'Pay Suppliers',
    ];
    found.sort((a, b) {
      final ai = first.indexOf(a.title);
      final bi = first.indexOf(b.title);
      if (ai < 0 && bi < 0) {
        return widget.services.indexOf(a).compareTo(widget.services.indexOf(b));
      }
      if (ai < 0) return 1;
      if (bi < 0) return -1;
      return ai.compareTo(bi);
    });
    return found;
  }

  Widget _reveal(Widget child, int start, int end) => RouteComponentEntrance(
    delay: Duration(milliseconds: start),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final visible = _visibleServices;
    final quick = widget.services
        .where((s) => _favourites.contains(s.title) && !s.disabled)
        .take(4)
        .toList();
    return CustomScrollView(
      controller: widget.scrollController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      cacheExtent: 600,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            112 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _reveal(
                SizedBox(
                  height: 62,
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _CharacterRevealText(
                        key: const ValueKey('dashboard-headline-reveal'),
                        text: 'Keep your day moving.',
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                          color: _dashInk,
                        ),
                        duration: const Duration(milliseconds: 850),
                      ),
                      const SizedBox(height: 3),
                      _CharacterRevealText(
                        key: const ValueKey('dashboard-subtitle-reveal'),
                        text: 'Quick access to the services you use most.',
                        style: const TextStyle(fontSize: 11, color: _dashMuted),
                        duration: const Duration(milliseconds: 1050),
                        characterDelay: const Duration(milliseconds: 18),
                      ),
                    ],
                  ),
                ),
                100,
                520,
              ),
              const SizedBox(height: 8),
              _reveal(_balanceModule(), 180, 730),
              const SizedBox(height: 10),
              _reveal(_quickActionsPanel(quick), 240, 590),
              const SizedBox(height: 10),
              _reveal(_exploreServicesPanel(visible), 300, 650),
              const SizedBox(height: 28),
              _reveal(_promotion(), 360, 710),
              const SizedBox(height: 14),
              _reveal(_reportsCard(), 400, 750),
              const SizedBox(height: 14),
              _reveal(_supplyOrdersCard(), 400, 750),
              const SizedBox(height: 10),
              SizedBox(
                height: 188,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 680),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, .09),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: _closingVisible
                      ? _dashboardClosing(
                          key: const ValueKey('closing-visible'),
                        )
                      : const SizedBox.expand(key: ValueKey('closing-hidden')),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _exploreServicesPanel(List<_Service> visible) => Container(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(18),
        top: Radius.circular(18),
      ),
      border: Border.all(color: const Color(0xFFE2E6EC)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x080E1B31),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _CharacterRevealText(
          key: ValueKey('explore-services-reveal'),
          text: 'Explore All Services',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: -.3,
            color: _dashInk,
          ),
          duration: Duration(milliseconds: 850),
        ),
        const SizedBox(height: 3),
        const Text(
          'Browse payments and tools for your store.',
          style: TextStyle(color: Color(0xFF9299A4), fontSize: 10),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 44,
          child: TextField(
            controller: _search,
            onTapOutside: (event) =>
                FocusManager.instance.primaryFocus?.unfocus(),
            onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            style: const TextStyle(fontSize: 14, color: _dashInk),
            decoration: InputDecoration(
              hintText: 'Find a service...',
              hintStyle: const TextStyle(
                color: Color(0xFF647184),
                fontSize: 12,
              ),
              prefixIcon: const Icon(Icons.search, color: _dashMuted, size: 18),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: _search.clear,
                      icon: const Icon(Icons.close, size: 18),
                    ),
              filled: true,
              fillColor: const Color(0xFFF9FAFC),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE1E5EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _dashRed, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(height: 11),
        SizedBox(
          height: 32,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final category in [
                'All',
                'Payments',
                'Vouchers',
                'Reports',
                'Account',
                'Favourites',
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    showCheckmark: false,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    selectedColor: const Color(0xFFC71926),
                    backgroundColor: const Color(0xFFF8F9FB),
                    side: BorderSide(
                      color: _category == category
                          ? const Color(0xFFC71926)
                          : const Color(0xFFE4E7EC),
                    ),
                    labelStyle: TextStyle(
                      color: _category == category
                          ? Colors.white
                          : const Color(0xFF414C5B),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _category = category);
                    },
                  ),
                ),
            ],
          ),
        ),
        _serviceResultsList(visible),
      ],
    ),
  );

  Widget _serviceResultsList(List<_Service> visible) {
    final items = visible;
    return SizedBox(
      height: 248,
      child: items.isEmpty
          ? const Center(
              child: Text(
                'No matching services found.',
                style: TextStyle(color: _dashMuted),
              ),
            )
          : Scrollbar(
              controller: _serviceListController,
              thumbVisibility: true,
              trackVisibility: false,
              thickness: 3,
              radius: const Radius.circular(8),
              interactive: true,
              child: ListView.separated(
                controller: _serviceListController,
                padding: const EdgeInsets.only(top: 8, bottom: 4, right: 8),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) => _ServiceRow(
                  service: items[index],
                  favourite: _favourites.contains(items[index].title),
                  onTap: () => widget.onServiceTap(items[index]),
                  onFavourite: () => _toggleFavourite(items[index]),
                ),
              ),
            ),
    );
  }

  Widget _balanceModule() => GestureDetector(
    onTap: () {
      HapticFeedback.selectionClick();
      setState(() => _balanceCardFlipped = !_balanceCardFlipped);
    },
    onHorizontalDragEnd: (details) {
      if ((details.primaryVelocity ?? 0).abs() > 120) {
        HapticFeedback.selectionClick();
        setState(() => _balanceCardFlipped = !_balanceCardFlipped);
      }
    },
    child: AnimatedSize(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: 202,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: _balanceCardFlipped ? math.pi : 0),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
          builder: (context, angle, _) {
            final showBack = angle > math.pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0015)
                ..rotateY(angle),
              child: showBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: _balanceSummaryCard(),
                    )
                  : _balanceCard(),
            );
          },
        ),
      ),
    ),
  );

  Widget _balanceSummaryCard() {
    final labels = [
      'Standard wallet',
      'Bills wallet',
      'Credit limit',
      'Commission',
      'Swipe wallet',
      'Loyalty wallet',
    ];
    final icons = [
      Icons.account_balance_wallet_outlined,
      Icons.receipt_long_outlined,
      Icons.credit_score_outlined,
      Icons.trending_up_rounded,
      Icons.swap_horiz_rounded,
      Icons.loyalty_outlined,
    ];
    final amounts = List.generate(
      6,
      (index) => widget.demoBalances?[index + 1] ?? 'R —',
    );

    return Container(
      height: 202,
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF193C53), Color(0xFF287A70)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F0E1B31),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: _CharacterRevealText(
                  key: ValueKey('balance-summary-reveal'),
                  text: 'Balance summary',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  duration: Duration(milliseconds: 850),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _balanceCardFlipped = false),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.flip_rounded, size: 17),
                label: const Text(
                  'Flip',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 1),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'OTHER BALANCES',
                        style: TextStyle(
                          color: Color(0xFFCDE5DE),
                          fontSize: 8,
                          letterSpacing: .7,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      for (var i = 0; i < 6; i++)
                        Expanded(
                          child: _balanceLegendRow(
                            icons[i],
                            labels[i],
                            amounts[i],
                            i,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 7),
                    decoration: BoxDecoration(
                      color: const Color(0x20FFFFFF),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: const Color(0x35FFFFFF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.account_balance_rounded,
                          color: Color(0xFFD2EEE4),
                          size: 20,
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'TOTAL DUE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFCDE5DE),
                            fontSize: 10,
                            letterSpacing: .8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.demoBalances?[7] ?? 'R —',
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceLegendRow(
    IconData icon,
    String label,
    String amount,
    int index,
  ) => Expanded(
    child: Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: [
              const Color(0xFF72D6B4),
              const Color(0xFFF7CB66),
              const Color(0xFF91B8FA),
              const Color(0xFFF59C88),
              const Color(0xFFC7A7F2),
              const Color(0xFF78D8E2),
            ][index],
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xDFFFFFFF), fontSize: 11),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          amount,
          maxLines: 1,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _quickActionsPanel(List<_Service> quick) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE6E2E3)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: _CharacterRevealText(
                key: ValueKey('quick-actions-reveal'),
                text: 'Quick actions',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: _dashInk,
                ),
                duration: Duration(milliseconds: 850),
              ),
            ),
            Material(
              color: const Color(0xFFFDF2F3),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: _customize,
                borderRadius: BorderRadius.circular(10),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.tune_rounded, size: 13, color: _dashRed),
                      SizedBox(width: 4),
                      Text(
                        'Customize',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _dashRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Manage your daily transactions.',
            style: TextStyle(color: Color(0xFF9299A4), fontSize: 10),
          ),
        ),
        const SizedBox(height: 8),
        for (var row = 0; row < (quick.length + 1) ~/ 2; row++) ...[
          if (row > 0) const SizedBox(height: 6),
          Row(
            children: [
              for (var col = 0; col < 2; col++)
                if (row * 2 + col < quick.length)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: col == 0 ? 7 : 0),
                      child: _QuickAction(
                        service: quick[row * 2 + col],
                        onTap: () => widget.onServiceTap(quick[row * 2 + col]),
                      ),
                    ),
                  )
                else
                  const Spacer(),
            ],
          ),
        ],
      ],
    ),
  );

  Widget _balanceCard() => Container(
    constraints: const BoxConstraints(minHeight: 202),
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(22)),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFA90F25), Color(0xFFD71926), Color(0xFFE96913)],
        stops: [0, .55, 1],
      ),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: Transform.rotate(
              angle: .61,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(42),
                  border: Border.all(color: const Color(0x14FFFFFF), width: 27),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Available balance',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: widget.balanceVisible
                          ? 'Hide balance'
                          : 'Show balance',
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.onBalanceVisibilityChanged(
                            !widget.balanceVisible,
                          );
                        },
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: const Color(0x29FFFFFF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            widget.balanceVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Active',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 5),
                        _ActiveStatusDot(),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    widget.balanceVisible
                        ? (widget.demoBalances?[0] ?? 'R —')
                        : 'R ••••••',
                    key: ValueKey(widget.balanceVisible),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 33,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),
                if (widget.balanceVisible && widget.demoBalances == null)
                  const Text(
                    'Balance unavailable',
                    style: TextStyle(color: Color(0xFFFFF0E9), fontSize: 10),
                  ),
                const SizedBox(height: 3),
                const Text(
                  'Standard account · PTG999',
                  style: TextStyle(color: Color(0xFFFFF0E9), fontSize: 11),
                ),
                const SizedBox(height: 6),
                const Divider(color: Color(0x40FFFFFF), height: 1),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Standard wallet',
                            style: TextStyle(
                              color: Color(0xFFFFF0E9),
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            widget.balanceVisible
                                ? (widget.demoBalances?[1] ?? 'R —')
                                : 'R ••••••',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.swap_horiz_rounded,
                          color: Color(0xDFFFFFFF),
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Swipe for balances',
                          style: TextStyle(
                            color: Color(0xDFFFFFFF),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  void _customize() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, refreshSheet) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.5,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              children: [
                const Text(
                  'Customize quick actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _dashInk,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.services
                        .where((service) => !service.disabled)
                        .length,
                    itemBuilder: (context, index) {
                      final service = widget.services
                          .where((service) => !service.disabled)
                          .elementAt(index);
                      return ListTile(
                        title: Text(service.title),
                        leading: Icon(service.icon, color: service.iconColor),
                        trailing: Icon(
                          _favourites.contains(service.title)
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFD59A2A),
                        ),
                        onTap: () {
                          _toggleFavourite(service);
                          refreshSheet(() {});
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _supplyOrdersCard() => Container(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE2E6EC)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x080E1B31),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: _CharacterRevealText(
                key: ValueKey('supply-orders-reveal'),
                text: 'Supply orders',
                style: TextStyle(
                  color: _dashInk,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.3,
                ),
                duration: Duration(milliseconds: 850),
              ),
            ),
            TextButton(
              onPressed: _openSupplierOrders,
              style: TextButton.styleFrom(
                foregroundColor: _dashRed,
                backgroundColor: const Color(0xFFFDF2F3),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View more',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 15),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          _supplyDescriptions[_supplyIndex],
          style: const TextStyle(color: Color(0xFF858E9A), fontSize: 12),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 178,
          child: PageView(
            controller: _supplyController,
            onPageChanged: (index) => setState(() => _supplyIndex = index),
            children: [
              _productShowcase(),
              _supplierRatings(),
              _nearbySuppliers(),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _supplyArrow(left: true),
            const SizedBox(width: 8),
            _supplyArrow(left: false),
          ],
        ),
      ],
    ),
  );

  Widget _dashboardClosing({Key? key}) => Column(
    key: key,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFFCEBED),
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.storefront_rounded, color: _dashRed, size: 21),
      ),
      const SizedBox(height: 10),
      const _CharacterRevealText(
        text: 'Here’s to growing together.',
        style: TextStyle(
          color: _dashInk,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -.55,
        ),
        duration: Duration(milliseconds: 1050),
        characterDelay: Duration(milliseconds: 25),
      ),
      const SizedBox(height: 5),
      const Text(
        'Top it Up is here for every step of your retail journey.',
        textAlign: TextAlign.center,
        style: TextStyle(color: _dashMuted, fontSize: 12),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _showContactOptions,
        icon: const Icon(Icons.support_agent_rounded, size: 18),
        label: const Text('Contact Top it Up'),
        style: OutlinedButton.styleFrom(
          foregroundColor: _dashRed,
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFE9C7CB)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          shape: const StadiumBorder(),
        ),
      ),
    ],
  );

  Widget _supplyArrow({required bool left}) => Material(
    color: const Color(0xFFF7F8FA),
    borderRadius: BorderRadius.circular(10),
    child: InkWell(
      onTap: () {
        final duration = const Duration(milliseconds: 350);
        if (left) {
          _supplyController.previousPage(
            duration: duration,
            curve: Curves.easeOutCubic,
          );
        } else {
          _supplyController.nextPage(
            duration: duration,
            curve: Curves.easeOutCubic,
          );
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 38,
        height: 34,
        child: Icon(
          left ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
          size: 17,
          color: _dashInk,
        ),
      ),
    ),
  );

  static const _supplyDescriptions = [
    'Browse products and wholesale prices',
    'Trusted suppliers, rated by retailers',
    'Find stock providers close to your store',
  ];

  Widget _productShowcase() => Column(
    children: [
      Expanded(
        child: _productImageCard(
          name: 'Mixed fruit juice · 24 pack',
          supplier: 'FreshWave Beverages',
          detail: 'Cold drinks & juices',
          price: 'R 268.00',
          imageUrl:
              'https://images.unsplash.com/photo-1613478223719-2ab802602423?w=480',
        ),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: _productImageCard(
          name: 'Market vegetables · 10 kg',
          supplier: 'Green Basket Produce',
          detail: 'Fresh vegetables',
          price: 'R 185.00',
          imageUrl:
              'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=480',
        ),
      ),
    ],
  );

  Widget _productImageCard({
    required String name,
    required String supplier,
    required String detail,
    required String price,
    required String imageUrl,
  }) => Container(
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFBFC),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFE9EDF1)),
    ),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            imageUrl,
            width: 58,
            height: 58,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 58,
              height: 58,
              color: const Color(0xFFEAF1ED),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: Color(0xFF258456),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _dashInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                supplier,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _dashMuted, fontSize: 11),
              ),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF9299A4), fontSize: 10),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          price,
          style: const TextStyle(
            color: Color(0xFF15734F),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  Widget _supplierRatings() => Column(
    children: [
      Expanded(
        child: _supplierInfoRow(
          icon: Icons.storefront_outlined,
          name: 'FreshWave Beverages',
          subtitle: 'Drinks & chilled products',
          rating: '4.9',
          reviews: '236 retailer ratings',
          accent: const Color(0xFF258456),
        ),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: _supplierInfoRow(
          icon: Icons.eco_outlined,
          name: 'Green Basket Produce',
          subtitle: 'Fresh fruit & vegetables',
          rating: '4.8',
          reviews: '184 retailer ratings',
          accent: const Color(0xFF258456),
        ),
      ),
    ],
  );

  Widget _nearbySuppliers() => Column(
    children: [
      Expanded(
        child: _supplierInfoRow(
          icon: Icons.location_on_outlined,
          name: 'Daily Foods Wholesale',
          subtitle: 'Central market · 2.4 km',
          rating: 'Open',
          reviews: 'Next delivery today',
          accent: const Color(0xFF3567B7),
        ),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: _supplierInfoRow(
          icon: Icons.location_on_outlined,
          name: 'Green Basket Produce',
          subtitle: 'North district · 4.1 km',
          rating: 'Open',
          reviews: 'Next delivery tomorrow',
          accent: const Color(0xFF3567B7),
        ),
      ),
    ],
  );

  Widget _supplierInfoRow({
    required IconData icon,
    required String name,
    required String subtitle,
    required String rating,
    required String reviews,
    required Color accent,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFBFC),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFE9EDF1)),
    ),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _dashInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _dashMuted, fontSize: 10),
              ),
              Text(
                reviews,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF9299A4), fontSize: 9),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              rating == 'Open'
                  ? Icons.check_circle_rounded
                  : Icons.star_rounded,
              color: rating == 'Open' ? accent : const Color(0xFFF2B544),
              size: 17,
            ),
            Text(
              rating,
              style: const TextStyle(
                color: _dashInk,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  void _openSupplierOrders() {
    final service = widget.services
        .where((s) => s.title == 'Supplier Orders')
        .firstOrNull;
    if (service != null) widget.onServiceTap(service);
  }

  Widget _reportsCard() => Container(
    padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE2E6EC)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x080E1B31),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: _CharacterRevealText(
                key: ValueKey('business-reports-reveal'),
                text: 'Business reports',
                style: TextStyle(
                  color: _dashInk,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.3,
                ),
                duration: Duration(milliseconds: 850),
              ),
            ),
            TextButton(
              onPressed: () {
                final report = widget.services
                    .where((s) => s.title == 'Sales & Shift Reports')
                    .firstOrNull;
                if (report != null) widget.onServiceTap(report);
              },
              style: TextButton.styleFrom(
                foregroundColor: _dashRed,
                backgroundColor: const Color(0xFFFDF2F3),
                padding: const EdgeInsets.symmetric(horizontal: 11),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View all',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 13),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Text(
          'Your activity at a glance',
          style: TextStyle(color: Color(0xFF9299A4), fontSize: 12),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _reportMetric(
                "Today's sales",
                'R 5,860',
                Icons.trending_up_rounded,
                const Color(0xFF13865E),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _reportMetric(
                'Transactions',
                '128',
                Icons.receipt_long_outlined,
                const Color(0xFF3567B7),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _reportMetric(
                'This week',
                '+12%',
                Icons.show_chart_rounded,
                const Color(0xFFD47717),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 12; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Container(
                      height: [
                        18,
                        24,
                        20,
                        32,
                        27,
                        38,
                        30,
                        44,
                        35,
                        41,
                        34,
                        47,
                      ][i].toDouble(),
                      decoration: BoxDecoration(
                        color: i == 11 ? _dashRed : const Color(0xFFDDE8E5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '12:00 AM',
              style: TextStyle(color: Color(0xFF9AA1AB), fontSize: 8),
            ),
            Text(
              'Sales activity',
              style: TextStyle(
                color: _dashMuted,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Now',
              style: TextStyle(color: Color(0xFF9AA1AB), fontSize: 8),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _reportMetric(
    String label,
    String value,
    IconData icon,
    Color accent,
  ) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F9FB),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE9EDF1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: accent),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: _dashInk,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: _dashMuted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _promotion() => Column(
    children: [
      SizedBox(
        height: 156,
        child: PageView.builder(
          controller: _promoController,
          itemCount: 3,
          onPageChanged: (index) => setState(() => _promoIndex = index),
          itemBuilder: (context, index) => _PromoBanner(
            index: index,
            onTap: () => widget.onServiceTap(
              widget.services.firstWhere(
                (s) => s.title == 'Wholesaler Payments',
              ),
            ),
          ),
        ),
      ),
      SizedBox(
        height: 26,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (index) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _promoController.animateToPage(
                index,
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: _promoIndex == index ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _promoIndex == index
                        ? _dashRed
                        : const Color(0xFFD7DBE1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _CharacterRevealText extends StatefulWidget {
  const _CharacterRevealText({
    required this.text,
    required this.style,
    required this.duration,
    this.characterDelay = const Duration(milliseconds: 28),
    super.key,
  });
  final String text;
  final TextStyle style;
  final Duration duration;
  final Duration characterDelay;
  @override
  State<_CharacterRevealText> createState() => _CharacterRevealTextState();
}

class _CharacterRevealTextState extends State<_CharacterRevealText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chars = widget.text.runes.map(String.fromCharCode).toList();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final count =
            (chars.length * Curves.easeOutCubic.transform(_controller.value))
                .ceil()
                .clamp(0, chars.length);
        return Text(
          chars.take(count).join(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: widget.style,
        );
      },
    );
  }
}

class _ActiveStatusDot extends StatefulWidget {
  const _ActiveStatusDot();
  @override
  State<_ActiveStatusDot> createState() => _ActiveStatusDotState();
}

class _ActiveStatusDotState extends State<_ActiveStatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.lerp(
          const Color(0xFF68D391),
          const Color(0xFFA6F0BE),
          _pulse.value,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF8BE7A8,
            ).withValues(alpha: .25 + _pulse.value * .35),
            blurRadius: 3 + _pulse.value * 4,
            spreadRadius: _pulse.value,
          ),
        ],
      ),
    ),
  );
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.index, required this.onTap});
  final int index;
  final VoidCallback onTap;

  static const _content = [
    (
      'SUPPLIER PAYMENTS',
      'Pay smarter.\nGrow faster.',
      [Color(0xFF124E3C), Color(0xFF208466)],
    ),
    (
      'STORE TRANSFERS',
      'Move money.\nStay in control.',
      [Color(0xFF17436B), Color(0xFF347CB6)],
    ),
    (
      'BUSINESS TOOLS',
      'More services.\nMore opportunity.',
      [Color(0xFF48317A), Color(0xFF8760C4)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final content = _content[index];
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 156,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(colors: content.$3),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 3,
              top: 40,
              child: _PromoPaymentArt(
                tint: index == 0
                    ? const Color(0xFF3765BE)
                    : index == 1
                    ? const Color(0xFF56A0E3)
                    : const Color(0xFF9877E2),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  content.$1,
                  style: const TextStyle(
                    color: Color(0xFFD4F0E5),
                    fontSize: 9,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  content.$2,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 1.15,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -.6,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x26FFFFFF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Explore service →',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoPaymentArt extends StatelessWidget {
  const _PromoPaymentArt({this.tint = const Color(0xFF3765BE)});
  final Color tint;
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -.21,
    child: SizedBox(
      width: 99,
      height: 82,
      child: Stack(
        children: [
          Positioned(
            left: 12,
            top: 14,
            child: Container(
              width: 85,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF104D42),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Positioned(
            left: 2,
            top: 4,
            child: Container(
              width: 85,
              height: 60,
              decoration: BoxDecoration(
                color: tint,
                border: Border.all(color: const Color(0xFF83A2ED), width: 6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Align(
                alignment: Alignment(0.55, .25),
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Color(0xFFFFD074),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _QuickAction extends StatefulWidget {
  const _QuickAction({required this.service, required this.onTap});
  final _Service service;
  final VoidCallback onTap;
  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => _pressed = true),
    onTapUp: (_) => setState(() => _pressed = false),
    onTapCancel: () => setState(() => _pressed = false),
    onTap: () {
      HapticFeedback.selectionClick();
      widget.onTap();
    },
    child: Column(
      children: [
        AnimatedScale(
          scale: _pressed ? .98 : 1,
          duration: const Duration(milliseconds: 150),
          child: SizedBox(
            width: double.infinity,
            height: 84,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFB),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE8E7EA)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: widget.service.iconColor.withValues(
                                alpha: .10,
                              ),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              widget.service.icon,
                              color: widget.service.iconColor,
                              size: 19,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.north_east_rounded,
                            size: 12,
                            color: Color(0xFF9AA1AB),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        switch (widget.service.title) {
                          'Transfer to Wallet' => 'Transfer Wallet',
                          'Transfer to Stores' => 'Transfer Stores',
                          'Wholesaler Payments' => 'Pay Wholesaler',
                          _ => widget.service.title,
                        },
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF303A48),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.service.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF89919C),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.service,
    required this.favourite,
    required this.onTap,
    required this.onFavourite,
  });
  final _Service service;
  final bool favourite;
  final VoidCallback onTap;
  final VoidCallback onFavourite;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: service.disabled
          ? () => _showComingSoonToast(context, service.title)
          : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E5EC)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x080E1B31),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: service.iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(service.icon, color: service.iconColor, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    service.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _dashInk,
                      fontSize: 12,
                      letterSpacing: -.15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    service.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _dashMuted, fontSize: 10),
                  ),
                ],
              ),
            ),
            if (service.disabled)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF0F4),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Text(
                  'Coming soon',
                  style: TextStyle(
                    fontSize: 9,
                    color: Color(0xFF4E5969),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              IconButton(
                tooltip: favourite ? 'Remove favourite' : 'Add favourite',
                onPressed: onFavourite,
                icon: favourite
                    ? const Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: Color(0xFFF4C86C),
                            size: 17,
                          ),
                          Icon(
                            Icons.star_border_rounded,
                            color: Color(0xFFA56C0C),
                            size: 17,
                          ),
                        ],
                      )
                    : const Icon(
                        Icons.star_border_rounded,
                        color: Color(0xFF7B8593),
                        size: 17,
                      ),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: EdgeInsets.zero,
              ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF687587),
              size: 14,
            ),
          ],
        ),
      ),
    ),
  );
}

void _showComingSoonToast(BuildContext context, String title) =>
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$title is coming soon.')));

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: const Center(child: Text('Coming Soon')),
  );
}

class _Service {
  const _Service(
    this.title,
    this.subtitle,
    this.icon,
    this.iconBackground,
    this.iconColor,
    this.screen, {
    this.disabled = false,
    this.danger = false,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final Widget screen;
  final bool disabled;
  final bool danger;
}
