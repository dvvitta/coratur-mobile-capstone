import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../models/jelajah_models.dart';
import '../models/jelajah_stage_models.dart';
import '../repositories/explore_repository.dart';
import '../services/jelajah_progress_service.dart';
import '../widgets/jelajah_card.dart';
import '../widgets/jelajah_category_chips.dart';
import '../widgets/jelajah_header.dart';
import 'jelajah_stage_level_screen.dart';

class JelajahScreen extends StatefulWidget {
  const JelajahScreen({
    super.key,
    this.items = defaultItems,
    this.initialCategory,
    this.exploreRepository,
    this.progressService,
  });

  final List<JelajahItem> items;

  /// null berarti chip "Semua" aktif.
  final JelajahCategory? initialCategory;
  final ExploreRepository? exploreRepository;
  final JelajahProgressService? progressService;

  static const List<JelajahItem> defaultItems = [
    JelajahItem(
      id: 'kenali-huruf',
      title: 'Kenali Huruf',
      description: 'Yuk belajar mengenal huruf bersama harimau!',
      category: JelajahCategory.membaca,
      levelLabel: '3 Stage • 0x Dikerjakan',
      imageAssetPath: AssetPaths.jelajahKenaliHuruf,
      routeName: AppRoutes.kenaliHuruf,
      featureKind: JelajahFeatureKind.kenaliHuruf,
    ),
    JelajahItem(
      id: 'hitung-hewan',
      title: 'Hitung Hewan',
      description: 'Yuk hitung hewan di kebun binatang!',
      category: JelajahCategory.berhitung,
      levelLabel: '4 Stage • 0x Dikerjakan',
      imageAssetPath: AssetPaths.jelajahHitungHewan,
      routeName: AppRoutes.hitungHewan,
      featureKind: JelajahFeatureKind.hitungHewan,
    ),
  ];

  @override
  State<JelajahScreen> createState() => _JelajahScreenState();
}

class _JelajahScreenState extends State<JelajahScreen> {
  JelajahCategory? _selectedCategory;
  late final JelajahProgressService _progressService;
  Map<String, int> _stageCounts = const {};

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _progressService = widget.progressService ?? JelajahProgressService();
    _loadProgress();
    if (widget.exploreRepository != null) {
      widget.exploreRepository!.fetchActivities().catchError((_) => const <ExploreActivity>[]);
    }
  }

  Future<void> _loadProgress() async {
    final counts = await _progressService.loadCounts();
    if (!mounted) return;
    setState(() => _stageCounts = counts);
  }

  String? _progressLabelFor(JelajahItem item) {
    final kind = item.featureKind;
    if (kind == null) return null;
    final summary = _progressService.summarize(kind, _stageCounts);
    if (summary.totalPlays == 0) {
      return '${summary.totalStages} Stage • Belum dimainkan';
    }
    return '${summary.completedStages}/${summary.totalStages} Stage • ${summary.totalPlays}x Dikerjakan';
  }

  List<JelajahItem> get _visibleItems {
    final category = _selectedCategory;
    if (category == null) return widget.items;
    return widget.items.where((item) => item.category == category).toList();
  }

  void _onSelectCategory(JelajahCategory? category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  Future<void> _onOpenItem(JelajahItem item) async {
    final featureKind = item.featureKind;
    if (featureKind != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => JelajahStageLevelScreen(
            feature: featureKind,
            progressService: _progressService,
            exploreRepository: widget.exploreRepository,
          ),
        ),
      );
      await _loadProgress();
      return;
    }

    if (item.id == 'gambar-kucing') {
      Navigator.of(context)
          .pushNamed(AppRoutes.sketchChallenge, arguments: 'cat');
      return;
    }

    final routeName = item.routeName;
    if (routeName != null) {
      Navigator.of(context).pushNamed(routeName);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.title} segera hadir!'),
        backgroundColor: const Color(0xFF6C42F5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  double _cardHeight(
    double availableWidth, {
    required int crossAxisCount,
    required double horizontalPadding,
    required double crossSpacing,
    required bool compact,
  }) {
    final cardPadding = compact ? 8.0 : 10.0;
    final thumbnailAspect = compact ? 1.85 : 1.62;

    final cardWidth =
        (availableWidth -
            horizontalPadding * 2 -
            crossSpacing * (crossAxisCount - 1)) /
        crossAxisCount;
    final thumbnailHeight = (cardWidth - cardPadding * 2) / thumbnailAspect;

    final scaler = MediaQuery.textScalerOf(context);
    final titleHeight = scaler.scale(compact ? 13 : 15) * 1.15 * 2;
    final descriptionHeight = scaler.scale(compact ? 10 : 10.5) * 1.35 * 2;

    return cardPadding * 2 +
        thumbnailHeight +
        (compact ? 6 : 9) +
        titleHeight +
        3 +
        descriptionHeight +
        (compact ? 5 : 8) +
        26 +
        4;
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _visibleItems;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFF5F6FF),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5FD),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layoutMode = resolveAppLayoutMode(constraints.biggest);
              final isPhoneLandscape =
                  layoutMode == AppLayoutMode.phoneLandscape;
              final isLandscape = layoutMode.isLandscape;

              if (isPhoneLandscape) {
                return _buildPhoneLandscapeBody(
                  visibleItems: visibleItems,
                  maxWidth: constraints.maxWidth,
                );
              }

              final crossAxisCount = isLandscape
                  ? (constraints.maxWidth >= 1200 ? 5 : 4)
                  : 2;
              final horizontalPadding = isLandscape ? 28.0 : 20.0;
              final crossSpacing = isLandscape ? 16.0 : 14.0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  JelajahHeader(
                    onBack: () => Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (route) => false,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      left: horizontalPadding,
                      right: isLandscape ? 110 : 20,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        key: const Key('jelajah_tts_debug_button'),
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.ttsVoiceDebug),
                        icon: const Icon(
                          Icons.record_voice_over_rounded,
                          size: 17,
                        ),
                        label: const Text('Tes Suara TalkingTiger'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF6C42F5),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  JelajahCategoryChips(
                    selectedCategory: _selectedCategory,
                    onSelectCategory: _onSelectCategory,
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ScrollConfiguration(
                      behavior: const JelajahScrollBehavior().copyWith(
                        overscroll: false,
                      ),
                      child: GridView.builder(
                        key: const Key('jelajah_grid'),
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          2,
                          horizontalPadding,
                          24,
                        ),
                        physics: const ClampingScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: crossSpacing,
                          mainAxisSpacing: 16,
                          mainAxisExtent: _cardHeight(
                            constraints.maxWidth,
                            crossAxisCount: crossAxisCount,
                            horizontalPadding: horizontalPadding,
                            crossSpacing: crossSpacing,
                            compact: false,
                          ),
                        ),
                        itemCount: visibleItems.length,
                        itemBuilder: (context, index) {
                          final item = visibleItems[index];
                          return JelajahCard(
                            item: item,
                            progressLabel: _progressLabelFor(item),
                            onTap: () => _onOpenItem(item),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneLandscapeBody({
    required List<JelajahItem> visibleItems,
    required double maxWidth,
  }) {
    final crossAxisCount = maxWidth >= 760 ? 4 : 3;
    const horizontalPadding = 16.0;
    const crossSpacing = 12.0;

    return ScrollConfiguration(
      behavior: const JelajahScrollBehavior().copyWith(overscroll: false),
      child: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                JelajahHeader(
                  compact: true,
                  onBack: () => Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.home,
                    (route) => false,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: JelajahCategoryChips(
                        selectedCategory: _selectedCategory,
                        onSelectCategory: _onSelectCategory,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: TextButton.icon(
                        key: const Key('jelajah_tts_debug_button'),
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.ttsVoiceDebug),
                        icon: const Icon(
                          Icons.record_voice_over_rounded,
                          size: 15,
                        ),
                        label: const Text(
                          'Tes Suara',
                          style: TextStyle(fontSize: 12),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF6C42F5),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              horizontalPadding,
              2,
              horizontalPadding,
              20,
            ),
            sliver: SliverGrid(
              key: const Key('jelajah_grid'),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: crossSpacing,
                mainAxisSpacing: 12,
                mainAxisExtent: _cardHeight(
                  maxWidth,
                  crossAxisCount: crossAxisCount,
                  horizontalPadding: horizontalPadding,
                  crossSpacing: crossSpacing,
                  compact: true,
                ),
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = visibleItems[index];
                return JelajahCard(
                  item: item,
                  compact: true,
                  progressLabel: _progressLabelFor(item),
                  onTap: () => _onOpenItem(item),
                );
              }, childCount: visibleItems.length),
            ),
          ),
        ],
      ),
    );
  }
}
