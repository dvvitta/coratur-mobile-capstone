import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/app_loader.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../../features/home/widgets/home_background.dart';
import '../models/history_artwork_model.dart';
import '../repositories/history_repository.dart';
import '../widgets/history_artwork_card.dart';
import '../widgets/history_bottom_nav.dart';
import '../widgets/history_empty_state.dart';
import '../widgets/history_filter_tabs.dart';
import '../widgets/history_greeting_card.dart';

export '../widgets/history_filter_tabs.dart' show HistoryFilter;

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    this.initialFilter = HistoryFilter.semua,
    this.userName = 'Arka',
    this.isEmbedded = false,
    this.initialArtworks,
    this.repository,
  });

  final HistoryFilter initialFilter;
  final String userName;
  final bool isEmbedded;
  final List<HistoryArtwork>? initialArtworks;
  final HistoryRepository? repository;

  // ── Mock data (tidak diubah) ──────────────────────────────────────────────
  static const List<HistoryArtwork> mockArtworks = [
    HistoryArtwork(
      id: 'matahari',
      title: 'Matahari',
      levelLabel: 'Level 3 • Kupu-kupu',
      dateLabel: '12 Apr 2025',
      imageAssetPath: AssetPaths.historyArtMatahari,
      status: ArtworkStatus.completed,
      earnedStars: 3,
      totalStars: 3,
    ),
    HistoryArtwork(
      id: 'mobil',
      title: 'Mobil',
      levelLabel: 'Level 2 • Kendaraan',
      dateLabel: '10 Apr 2025',
      imageAssetPath: AssetPaths.historyArtMobil,
      status: ArtworkStatus.completed,
      earnedStars: 2,
      totalStars: 3,
    ),
    HistoryArtwork(
      id: 'kucing',
      title: 'Kucing',
      levelLabel: 'Level 2 • Hewan',
      dateLabel: '8 Apr 2025',
      imageAssetPath: AssetPaths.historyArtKucing,
      status: ArtworkStatus.completed,
      earnedStars: 2,
      totalStars: 3,
    ),
    HistoryArtwork(
      id: 'bunga',
      title: 'Bunga',
      levelLabel: 'Level 1 • Benda Sekitar',
      dateLabel: '6 Apr 2025',
      imageAssetPath: AssetPaths.historyArtBunga,
      status: ArtworkStatus.completed,
      earnedStars: 1,
      totalStars: 3,
    ),
  ];

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late HistoryFilter _currentFilter;
  late List<HistoryArtwork> _allArtworks;
  bool _loading = false;
  bool _failed = false;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _currentFilter = widget.initialFilter;
    _allArtworks =
        widget.initialArtworks ??
        (widget.userName == 'Arka' && widget.repository == null
            ? HistoryScreen.mockArtworks
            : const []);
    if (widget.repository != null && widget.initialArtworks == null) {
      _loadHistory();
    }
  }

  // ── Logic (tidak diubah) ──────────────────────────────────────────────────

  Future<void> _loadHistory() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final artworks = await widget.repository!.fetchHistory();
      if (mounted) setState(() => _allArtworks = artworks);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Pengganti grid saat belum ada karya yang bisa ditampilkan.
  Widget _buildPlaceholder() {
    if (_loading) return const AppLoader(message: 'Mengambil karyamu...');
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Karyamu belum bisa dimuat. Periksa jaringan, ya.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5F5A78),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('history_retry'),
                onPressed: _loadHistory,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    return HistoryEmptyState(
      onStartDrawing: _allArtworks.isEmpty ? _onStartDrawing : null,
      isEmbedded: widget.isEmbedded,
    );
  }

  void _onFilterChanged(HistoryFilter filter) =>
      setState(() => _currentFilter = filter);

  void _onStartDrawing() =>
      Navigator.of(context).pushNamed(AppRoutes.sketchChallengeLevels);

  List<HistoryArtwork> get _filteredArtworks {
    switch (_currentFilter) {
      case HistoryFilter.semua:
        return _allArtworks;
      case HistoryFilter.selesai:
        return _allArtworks
            .where((a) => a.status == ArtworkStatus.completed)
            .toList();
      case HistoryFilter.proses:
        return _allArtworks
            .where((a) => a.status == ArtworkStatus.inProgress)
            .toList();
    }
  }

  // Kalkulasi dari data real — bukan hardcode.
  int get _totalStars => _allArtworks.fold(0, (sum, a) => sum + a.earnedStars);

  int get _totalArtworks => _allArtworks.length;

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final displayed = _filteredArtworks;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: HomeBackground.baseColor,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: HomeBackground.baseColor,
        extendBody: true,
        bottomNavigationBar: widget.isEmbedded
            ? null
            : const HistoryBottomNav(),
        body: HomeBackground(
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final layoutMode = resolveAppLayoutMode(constraints.biggest);
                final isPhoneLandscape =
                    layoutMode == AppLayoutMode.phoneLandscape;
                final isTabletLandscape =
                    layoutMode == AppLayoutMode.tabletLandscape;
                final horizontalPadding = isTabletLandscape ? 28.0 : 20.0;

                if (isPhoneLandscape) {
                  return _buildPhoneLandscapeBody(
                    displayed: displayed,
                    horizontalPadding: horizontalPadding,
                    width: constraints.maxWidth,
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HistoryHeader(landscape: isTabletLandscape),
                    const SizedBox(height: 14),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: HistoryGreetingCard(
                        userName: widget.userName,
                        hasArtworks: _allArtworks.isNotEmpty,
                        totalStars: _totalStars,
                        totalArtworks: _totalArtworks,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: HistoryFilterTabs(
                        currentFilter: _currentFilter,
                        onFilterChanged: _onFilterChanged,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: displayed.isNotEmpty
                          ? _ArtworkGrid(
                              artworks: displayed,
                              isEmbedded: widget.isEmbedded,
                              landscape: isTabletLandscape,
                              maxWidth: constraints.maxWidth,
                            )
                          : _buildPlaceholder(),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildPhoneLandscapeBody({
    required List<HistoryArtwork> displayed,
    required double horizontalPadding,
    required double width,
  }) {
    final crossAxisCount = width >= 760 ? 4 : 3;
    final hasInProgress = displayed.any(
      (a) => a.status == ArtworkStatus.inProgress,
    );
    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(overscroll: false),
      child: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _HistoryHeader(compact: true),
                  const SizedBox(height: 8),
                  HistoryGreetingCard(
                    userName: widget.userName,
                    hasArtworks: _allArtworks.isNotEmpty,
                    totalStars: _totalStars,
                    totalArtworks: _totalArtworks,
                    compact: true,
                  ),
                  const SizedBox(height: 10),
                  HistoryFilterTabs(
                    currentFilter: _currentFilter,
                    onFilterChanged: _onFilterChanged,
                    compact: true,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          if (displayed.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                0,
                horizontalPadding,
                widget.isEmbedded ? 100 : 92,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: hasInProgress ? 210 : 186,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) =>
                      HistoryArtworkCard(artwork: displayed[i], compact: true),
                  childCount: displayed.length,
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: _buildPlaceholder(),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _HistoryHeader
// ─────────────────────────────────────────────────────────────────────────────

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({this.landscape = false, this.compact = false});

  final bool landscape;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: compact
          ? const EdgeInsets.only(top: 6)
          : EdgeInsets.fromLTRB(
              landscape ? 28 : 20,
              12,
              landscape ? 28 : 20,
              0,
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Karya Hebatku',
            style: TextStyle(
              fontSize: compact ? 18 : 22,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF1E1B4B),
              letterSpacing: -0.4,
            ),
          ),
          SizedBox(height: compact ? 1 : 2),
          Text(
            'Semua hasil kreativitasmu ada di sini',
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF7C719C),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ArtworkGrid
// ─────────────────────────────────────────────────────────────────────────────

class _ArtworkGrid extends StatelessWidget {
  const _ArtworkGrid({
    required this.artworks,
    required this.isEmbedded,
    this.landscape = false,
    this.maxWidth = 0,
  });

  final List<HistoryArtwork> artworks;
  final bool isEmbedded;
  final bool landscape;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = landscape ? (maxWidth >= 1100 ? 4 : 3) : 2;
    final hasInProgress = artworks.any(
      (a) => a.status == ArtworkStatus.inProgress,
    );
    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(overscroll: false),
      child: GridView.builder(
        padding: EdgeInsets.fromLTRB(
          landscape ? 28 : 20,
          4,
          landscape ? 28 : 20,
          isEmbedded ? 110 : 100,
        ),
        physics: const ClampingScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          // Landscape memakai 3-4 kolom agar kartu tidak melebar dan ruang
          // tablet terpakai rapi.
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: landscape ? 18 : 14,
          mainAxisSpacing: landscape ? 18 : 14,
          mainAxisExtent: landscape ? (hasInProgress ? 268 : 242) : 270,
        ),
        itemCount: artworks.length,
        itemBuilder: (_, i) => HistoryArtworkCard(artwork: artworks[i]),
      ),
    );
  }
}
