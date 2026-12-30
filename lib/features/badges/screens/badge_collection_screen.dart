import 'package:flutter/material.dart';

import '../../../core/widgets/app_loader.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../../core/widgets/curator_bottom_nav.dart';
import '../../home/widgets/home_background.dart';
import '../models/badge_item.dart';
import '../repositories/badge_repository.dart';

enum BadgeFilter { all, locked, owned }

class BadgeCollectionScreen extends StatefulWidget {
  const BadgeCollectionScreen({
    super.key,
    this.repository = const MockBadgeRepository(),
  });
  final BadgeRepository repository;
  @override
  State<BadgeCollectionScreen> createState() => _BadgeCollectionScreenState();
}

class _BadgeCollectionScreenState extends State<BadgeCollectionScreen> {
  List<BadgeItem> _badges = const [];
  BadgeFilter _filter = BadgeFilter.all;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBadges();
  }

  Future<void> _loadBadges() async {
    try {
      final badges = await widget.repository.fetchBadges();
      if (!mounted) return;
      setState(() {
        _badges = badges;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is AppFailure
            ? error.message
            : 'Badge belum bisa dimuat. Coba lagi ya!';
        _loading = false;
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _loadBadges();
  }

  Widget _buildStatus() => SliverFillRemaining(
    hasScrollBody: false,
    child: Center(
      child: _loading
          ? const AppLoader()
          : Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5F5A78),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _retry,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
    ),
  );

  List<BadgeItem> get _visibleBadges => _badges.where((badge) {
    return switch (_filter) {
      BadgeFilter.all => true,
      BadgeFilter.locked => badge.status == BadgeStatus.locked,
      BadgeFilter.owned => badge.status == BadgeStatus.owned,
    };
  }).toList();

  int get _ownedCount =>
      _badges.where((b) => b.status == BadgeStatus.owned).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeBackground.baseColor,
      extendBody: true,
      bottomNavigationBar: CuratorBottomNav(
        selectedIndex: NavIndex.profile,
        onDestinationSelected: (index) =>
            CuratorBottomNav.navigateTo(context, index),
      ),
      body: HomeBackground(
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layoutMode = resolveAppLayoutMode(constraints.biggest);
              if (layoutMode.isLandscape) {
                return _buildLandscape(
                  context,
                  compact: layoutMode == AppLayoutMode.phoneLandscape,
                );
              }
              return _buildPortrait(context);
            },
          ),
        ),
      ),
    );
  }

  /// Layout portrait: header, ringkasan, filter, lalu grid yang bisa discroll.
  Widget _buildPortrait(BuildContext context) {
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _Header(onBack: () => Navigator.of(context).pop()),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _Summary(owned: _ownedCount, total: _badges.length),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _Filters(
              selected: _filter,
              onSelected: (filter) => setState(() => _filter = filter),
            ),
          ),
        ),
        if (_loading || _error != null)
          _buildStatus()
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 126),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                final badge = _visibleBadges[index];
                return _BadgeCard(
                  badge: badge,
                  onTap: () => _showDetails(badge),
                );
              }, childCount: _visibleBadges.length),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 190,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent: 248,
              ),
            ),
          ),
      ],
    );
  }

  /// Layout landscape: semua konten mengalir ke bawah — header, ringkasan,
  /// filter, lalu galeri badge — tanpa membagi kiri dan kanan.
  Widget _buildLandscape(BuildContext context, {bool compact = false}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const maxContentWidth = 1360.0;
        final contentWidth = constraints.maxWidth > maxContentWidth
            ? maxContentWidth
            : constraints.maxWidth;
        final sidePadding =
            (constraints.maxWidth - contentWidth) / 2 + (compact ? 16 : 28);

        return CustomScrollView(
          key: const Key('badge_landscape_layout'),
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                sidePadding,
                compact ? 8 : 12,
                sidePadding,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: _Header(
                  onBack: () => Navigator.of(context).pop(),
                  compact: compact,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                sidePadding,
                compact ? 10 : 18,
                sidePadding,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: _Summary(
                  owned: _ownedCount,
                  total: _badges.length,
                  compact: compact,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                sidePadding,
                compact ? 10 : 16,
                sidePadding,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: _Filters(
                  selected: _filter,
                  compact: compact,
                  onSelected: (filter) => setState(() => _filter = filter),
                ),
              ),
            ),
            if (_loading || _error != null)
              _buildStatus()
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  sidePadding,
                  compact ? 12 : 18,
                  sidePadding,
                  compact ? 96 : 120,
                ),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final badge = _visibleBadges[index];
                    return _BadgeCard(
                      badge: badge,
                      compact: compact,
                      onTap: () => _showDetails(badge),
                    );
                  }, childCount: _visibleBadges.length),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: compact ? 190 : 215,
                    mainAxisSpacing: compact ? 12 : 14,
                    crossAxisSpacing: compact ? 12 : 14,
                    mainAxisExtent: compact ? 186 : 226,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _showDetails(BadgeItem badge) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _BadgeDetails(badge: badge),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, this.compact = false});
  final VoidCallback onBack;
  final bool compact;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _CircleButton(
        icon: Icons.arrow_back_rounded,
        onTap: onBack,
        compact: compact,
      ),
      SizedBox(width: compact ? 10 : 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Koleksi Badge',
              style: TextStyle(
                fontSize: compact ? 20 : 27,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF30216D),
                letterSpacing: -0.7,
              ),
            ),
            SizedBox(height: compact ? 2 : 5),
            Text(
              'Kumpulkan badge dan tunjukkan prestasi hebatmu!',
              style: TextStyle(
                fontSize: compact ? 11.5 : 13,
                color: const Color(0xFF77758A),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.compact = false,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final size = compact ? 38.0 : 46.0;
    return Material(
      color: Colors.white.withValues(alpha: 0.72),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: compact ? 20 : 24,
            color: const Color(0xFF7042F5),
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.owned,
    required this.total,
    this.compact = false,
  });
  final int owned;
  final int total;
  final bool compact;
  @override
  Widget build(BuildContext context) => Container(
    padding: compact
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
        : const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xCCFFFFFF),
      borderRadius: BorderRadius.circular(compact ? 20 : 28),
      border: Border.all(color: const Color(0xE6FFFFFF)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x147042F5),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Row(
      children: [
        Image.asset(
          'assets/badge/pelukis hebat.png',
          width: compact ? 56 : 90,
          height: compact ? 56 : 90,
          fit: BoxFit.contain,
        ),
        SizedBox(width: compact ? 10 : 12),
        Expanded(
          child: _SummaryValue(
            value: '$owned',
            label: 'Badge\nDidapatkan',
            compact: compact,
          ),
        ),
        Container(
          width: 1,
          height: compact ? 38 : 54,
          color: const Color(0xFFDCD4F1),
        ),
        Expanded(
          child: _SummaryValue(
            value: '$total',
            label: 'Total\nBadge',
            compact: compact,
          ),
        ),
      ],
    ),
  );
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.value,
    required this.label,
    this.compact = false,
  });
  final String value;
  final String label;
  final bool compact;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        style: TextStyle(
          fontSize: compact ? 19 : 24,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF30216D),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: compact ? 10.5 : 11.5,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF77758A),
          height: 1.2,
        ),
      ),
    ],
  );
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });
  final BadgeFilter selected;
  final ValueChanged<BadgeFilter> onSelected;
  final bool compact;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(compact ? 3 : 4),
    decoration: BoxDecoration(
      color: const Color(0xBFFFFFFF),
      borderRadius: BorderRadius.circular(compact ? 18 : 24),
      border: Border.all(color: const Color(0xE6FFFFFF)),
    ),
    child: Row(
      children: [
        _FilterButton(
          label: 'Semua',
          selected: selected == BadgeFilter.all,
          compact: compact,
          onTap: () => onSelected(BadgeFilter.all),
        ),
        _FilterButton(
          label: 'Terkunci',
          selected: selected == BadgeFilter.locked,
          compact: compact,
          onTap: () => onSelected(BadgeFilter.locked),
        ),
        _FilterButton(
          label: 'Dimiliki',
          selected: selected == BadgeFilter.owned,
          compact: compact,
          onTap: () => onSelected(BadgeFilter.owned),
        ),
      ],
    ),
  );
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: compact ? 7 : 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF7042F5) : Colors.transparent,
          borderRadius: BorderRadius.circular(compact ? 15 : 20),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 12 : 12.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : const Color(0xFF8E7FBB),
          ),
        ),
      ),
    ),
  );
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.badge,
    required this.onTap,
    this.compact = false,
  });
  final BadgeItem badge;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 20.0 : 28.0;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: compact
              ? const EdgeInsets.fromLTRB(10, 8, 10, 10)
              : const EdgeInsets.fromLTRB(12, 12, 12, 14),
          decoration: BoxDecoration(
            color: badge.cardColor,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x107042F5),
                blurRadius: 16,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(badge.assetPath, fit: BoxFit.contain),
              ),
              SizedBox(height: compact ? 4 : 7),
              Text(
                badge.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 12.5 : 13.5,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF30216D),
                ),
              ),
              SizedBox(height: compact ? 4 : 6),
              _StatusPill(status: badge.status, compact: compact),
              SizedBox(height: compact ? 4 : 6),
              Text(
                badge.status == BadgeStatus.owned
                    ? 'Diperoleh: ${badge.obtainedDate ?? 'Baru saja'}'
                    : badge.requirement,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 9.5 : 10.5,
                  color: const Color(0xFF77758A),
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, this.compact = false});
  final BadgeStatus status;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final owned = status == BadgeStatus.owned;
    final soon = status == BadgeStatus.comingSoon;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 8,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: owned ? const Color(0xFFE0F8EA) : const Color(0xD9FFFFFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            owned
                ? Icons.check_rounded
                : soon
                ? Icons.schedule_rounded
                : Icons.lock_outline_rounded,
            size: compact ? 11.5 : 13,
            color: owned ? const Color(0xFF20B879) : const Color(0xFF8E7FBB),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              owned
                  ? 'Dimiliki'
                  : soon
                  ? 'Segera Hadir'
                  : 'Terkunci',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 9.5 : 10.5,
                fontWeight: FontWeight.w800,
                color: owned
                    ? const Color(0xFF20B879)
                    : const Color(0xFF8E7FBB),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeDetails extends StatelessWidget {
  const _BadgeDetails({required this.badge});
  final BadgeItem badge;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
    decoration: const BoxDecoration(
      color: Color(0xFFF8F7FF),
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 4,
          decoration: BoxDecoration(
            color: Color(0xFFD9CEFF),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 18),
        Image.asset(
          badge.assetPath,
          width: 130,
          height: 130,
          fit: BoxFit.contain,
        ),
        Text(
          badge.name,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Color(0xFF30216D),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          badge.description,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF77758A)),
        ),
        const SizedBox(height: 10),
        Text(
          badge.status == BadgeStatus.owned
              ? 'Diperoleh: ${badge.obtainedDate ?? 'Baru saja'}'
              : badge.requirement,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF7042F5),
          ),
        ),
        if (badge.status == BadgeStatus.locked && badge.progress != null) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: 220,
            child: LinearProgressIndicator(
              value: badge.progress,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFF7042F5),
              backgroundColor: const Color(0xFFE3DAFD),
            ),
          ),
        ],
      ],
    ),
  );
}
