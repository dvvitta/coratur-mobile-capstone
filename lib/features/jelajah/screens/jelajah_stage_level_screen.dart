import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/services/sfx_service.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../sketch_challenge/widgets/level_gift_node.dart';
import '../../sketch_challenge/widgets/level_path_dots_painter.dart';
import '../models/hitung_hewan_level.dart';
import '../models/jelajah_stage_models.dart';
import '../repositories/explore_repository.dart';
import '../services/jelajah_progress_service.dart';
import 'hitung_hewan_screen.dart';
import 'kenali_huruf_screen.dart';
import 'susun_gambar_screen.dart';

/// Peta stage level bergaya Sketch Challenge untuk setiap fitur di Jelajah Cilik.
///
/// Menampilkan stage berurutan (terbuka, selesai, terkunci), badge jumlah
/// pengerjaan (`Nx`) pada tiap stage, serta navigasi ke permainan stage terpilih.
class JelajahStageLevelScreen extends StatefulWidget {
  const JelajahStageLevelScreen({
    super.key,
    required this.feature,
    this.progressService,
    this.exploreRepository,
  });

  final JelajahFeatureKind feature;
  final JelajahProgressService? progressService;
  final ExploreRepository? exploreRepository;

  @override
  State<JelajahStageLevelScreen> createState() =>
      _JelajahStageLevelScreenState();
}

class _JelajahStageLevelScreenState extends State<JelajahStageLevelScreen> {
  late final JelajahProgressService _progressService;
  late final ScrollController _scrollController;
  List<JelajahStageState> _stages = const [];
  late JelajahStageState _selectedStage;
  bool _loading = true;
  bool _navigating = false;

  static const _giftXRatio = 0.36;
  static const _giftYRatio = 0.19;

  @override
  void initState() {
    super.initState();
    _progressService = widget.progressService ?? JelajahProgressService();
    _scrollController = ScrollController();
    _loadStages();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadStages() async {
    final counts = await _progressService.loadCounts();
    if (!mounted) return;
    final built = _progressService.buildStages(widget.feature, counts);
    setState(() {
      _stages = built;
      _selectedStage = built.firstWhere(
        (s) => s.status == JelajahStageStatus.active,
        orElse: () => built.last,
      );
      _loading = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent * 0.35,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleStageCompleted(String stageId) async {
    final updated = await _progressService.recordStageCompletion(
      feature: widget.feature,
      stageId: stageId,
    );
    if (!mounted) return;
    final built = _progressService.buildStages(widget.feature, updated);
    setState(() {
      _stages = built;
      final match = built.where((s) => s.definition.stageId == stageId);
      if (match.isNotEmpty) {
        _selectedStage = match.first;
      }
    });
  }

  void _onStageTap(JelajahStageState stage) {
    if (stage.status == JelajahStageStatus.locked) {
      SfxService.instance.play(Sfx.locked);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Stage ini masih terkunci! Selesaikan stage sebelumnya dulu ya.',
            ),
            backgroundColor: Color(0xFF6B4DFF),
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }

    setState(() => _selectedStage = stage);
    _openSelectedStage();
  }

  Future<void> _openSelectedStage() async {
    if (_navigating) return;
    _navigating = true;
    try {
      final index = _stages.indexWhere(
        (s) => s.definition.stageId == _selectedStage.definition.stageId,
      );
      final safeIndex = index >= 0 ? index : 0;

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => switch (widget.feature) {
            JelajahFeatureKind.kenaliHuruf => KenaliHurufScreen(
              initialQuestionIndex: safeIndex,
              exploreRepository: widget.exploreRepository,
              onStageCompleted: _handleStageCompleted,
            ),
            JelajahFeatureKind.hitungHewan => HitungHewanScreen(
              level: hitungHewanLevels[safeIndex % hitungHewanLevels.length],
              exploreRepository: widget.exploreRepository,
              onStageCompleted: _handleStageCompleted,
            ),
            JelajahFeatureKind.susunGambar => SusunGambarScreen(
              initialLevelIndex: safeIndex,
              exploreRepository: widget.exploreRepository,
              onStageCompleted: _handleStageCompleted,
            ),
          },
        ),
      );

      if (mounted) {
        await _loadStages();
      }
    } finally {
      if (mounted) _navigating = false;
    }
  }

  void _onGiftTap() {
    final completed = _stages.where((s) => s.isCompleted).length;
    final allDone = completed >= _stages.length && _stages.isNotEmpty;
    SfxService.instance.play(allDone ? Sfx.success : Sfx.locked);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            allDone
                ? 'Hebat! Semua stage ${widget.feature.title} sudah kamu taklukkan! 🎉'
                : 'Selesaikan semua stage ${widget.feature.title} untuk membuka piala juara! 🏆',
          ),
          backgroundColor: allDone
              ? const Color(0xFF10B981)
              : const Color(0xFFEAB308),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFCDE7BE),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF7546F8)),
              )
            : _buildMap(),
      ),
    );
  }

  Widget _buildMap() {
    final completedCount = _stages.where((s) => s.isCompleted).length;
    final totalPlays = _stages.fold(0, (sum, s) => sum + s.completedCount);
    final totalStars = totalPlays * 5;

    return LayoutBuilder(
      builder: (context, constraints) {
        final mode = resolveAppLayoutMode(constraints.biggest);
        if (mode.isLandscape) {
          return _buildLandscape(
            constraints: constraints,
            compact: mode == AppLayoutMode.phoneLandscape,
            completedCount: completedCount,
            totalPlays: totalPlays,
            totalStars: totalStars,
          );
        }

        final w = constraints.maxWidth;
        final contentH = (constraints.maxHeight * 1.25).clamp(880.0, 1220.0);
        final allNodeCenters = [
          ..._stages.map(
            (s) => Offset(
              s.definition.xRatio * w,
              s.definition.yRatio * contentH,
            ),
          ),
          Offset(_giftXRatio * w, _giftYRatio * contentH),
        ];

        return Stack(
          fit: StackFit.expand,
          children: [
            ScrollConfiguration(
              behavior: const _NoStretchScrollBehavior(),
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                child: SizedBox(
                  width: w,
                  height: contentH,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        AssetPaths.jelajahStageBackground,
                        width: w,
                        height: contentH,
                        fit: BoxFit.cover,
                      ),
                      CustomPaint(
                        size: Size(w, contentH),
                        painter: LevelPathDotsPainter(
                          nodeCenters: allNodeCenters,
                        ),
                      ),
                      ..._stages.map(
                        (stage) => _JelajahStageNodeWidget(
                          stage: stage,
                          isSelected:
                              _selectedStage.definition.stageId ==
                              stage.definition.stageId,
                          screenWidth: w,
                          contentHeight: contentH,
                          accentColor: widget.feature.accentColor,
                          onTap: () => _onStageTap(stage),
                        ),
                      ),
                      LevelGiftNode(
                        xRatio: _giftXRatio,
                        yRatio: _giftYRatio,
                        screenWidth: w,
                        contentHeight: contentH,
                        onTap: _onGiftTap,
                      ),
                      const Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: SizedBox(height: 120),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    _JelajahStageHeader(
                      title: widget.feature.title,
                      totalPlays: totalPlays,
                      totalStars: totalStars,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 12),
                    _JelajahWorldBanner(
                      feature: widget.feature,
                      completedCount: completedCount,
                      totalStages: _stages.length,
                      totalPlays: totalPlays,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: SafeArea(
                top: false,
                child: _JelajahStageActionCard(
                  stage: _selectedStage,
                  onStart: _openSelectedStage,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLandscape({
    required BoxConstraints constraints,
    required bool compact,
    required int completedCount,
    required int totalPlays,
    required int totalStars,
  }) {
    final mapWidth = constraints.maxWidth * (compact ? 0.56 : 0.60);
    final mapHeight = constraints.maxHeight;
    final scale = compact ? 0.78 : 0.92;
    final allNodeCenters = [
      ..._stages.map(
        (s) => Offset(
          s.definition.xRatio * mapWidth,
          s.definition.yRatio * mapHeight,
        ),
      ),
      Offset(_giftXRatio * mapWidth, _giftYRatio * mapHeight),
    ];

    return Row(
      children: [
        SizedBox(
          width: mapWidth,
          height: mapHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                AssetPaths.jelajahStageLandscapeBackground,
                fit: BoxFit.cover,
              ),
              CustomPaint(
                size: Size(mapWidth, mapHeight),
                painter: LevelPathDotsPainter(
                  nodeCenters: allNodeCenters,
                  scale: scale,
                ),
              ),
              ..._stages.map(
                (stage) => _JelajahStageNodeWidget(
                  stage: stage,
                  isSelected:
                      _selectedStage.definition.stageId ==
                      stage.definition.stageId,
                  screenWidth: mapWidth,
                  contentHeight: mapHeight,
                  scale: scale,
                  accentColor: widget.feature.accentColor,
                  onTap: () => _onStageTap(stage),
                ),
              ),
              LevelGiftNode(
                xRatio: _giftXRatio,
                yRatio: _giftYRatio,
                screenWidth: mapWidth,
                contentHeight: mapHeight,
                scale: scale,
                onTap: _onGiftTap,
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: const Color(0xFFF6F4FF),
            padding: EdgeInsets.all(compact ? 14 : 24),
            child: SafeArea(
              left: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _JelajahStageHeader(
                    title: widget.feature.title,
                    totalPlays: totalPlays,
                    totalStars: totalStars,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(height: compact ? 10 : 16),
                  _JelajahWorldBanner(
                    feature: widget.feature,
                    completedCount: completedCount,
                    totalStages: _stages.length,
                    totalPlays: totalPlays,
                  ),
                  const Spacer(),
                  _JelajahStageActionCard(
                    stage: _selectedStage,
                    onStart: _openSelectedStage,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _JelajahStageHeader extends StatelessWidget {
  const _JelajahStageHeader({
    required this.title,
    required this.totalPlays,
    required this.totalStars,
    required this.onBack,
  });

  final String title;
  final int totalPlays;
  final int totalStars;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            key: const Key('jelajah_stage_back_button'),
            customBorder: const CircleBorder(),
            onTap: onBack,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFF8F6AF7),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x3343309A),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Color(0xFF3730A3),
              letterSpacing: -0.4,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFAE4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFDE8A5), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AssetPaths.star,
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${totalPlays}x Main',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF6B4DFF),
                      height: 1.1,
                    ),
                  ),
                  Text(
                    '$totalStars Poin',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E1B4B),
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JelajahWorldBanner extends StatelessWidget {
  const _JelajahWorldBanner({
    required this.feature,
    required this.completedCount,
    required this.totalStages,
    required this.totalPlays,
  });

  final JelajahFeatureKind feature;
  final int completedCount;
  final int totalStages;
  final int totalPlays;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xF0FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5DEFF), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1443309A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  feature.worldTag,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: feature.accentColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  feature.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF7546F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$completedCount/$totalStages Selesai',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Total ${totalPlays}x',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE9E3FF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JelajahStageNodeWidget extends StatelessWidget {
  const _JelajahStageNodeWidget({
    required this.stage,
    required this.isSelected,
    required this.screenWidth,
    required this.contentHeight,
    required this.accentColor,
    required this.onTap,
    this.scale = 1.0,
  });

  final JelajahStageState stage;
  final bool isSelected;
  final double screenWidth;
  final double contentHeight;
  final Color accentColor;
  final VoidCallback onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final def = stage.definition;
    final cx = def.xRatio * screenWidth;
    final cy = def.yRatio * contentHeight;

    final circleSize = (stage.status == JelajahStageStatus.locked ? 64 : 70) * scale;

    final Widget innerContent = switch (stage.status) {
      JelajahStageStatus.completed =>
        def.badgeGlyph != null
            ? Text(
                def.badgeGlyph!,
                style: TextStyle(
                  fontSize: 28 * scale,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              )
            : Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 36 * scale,
              ),
      JelajahStageStatus.active =>
        def.badgeGlyph != null
            ? Text(
                def.badgeGlyph!,
                style: TextStyle(
                  fontSize: 28 * scale,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              )
            : Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 36 * scale,
              ),
      JelajahStageStatus.locked => Icon(
        Icons.lock_rounded,
        color: const Color(0xFF7B61FF),
        size: 26 * scale,
      ),
    };

    final Color bgColor = switch (stage.status) {
      JelajahStageStatus.completed => const Color(0xFF22C55E),
      JelajahStageStatus.active => const Color(0xFF7546F8),
      JelajahStageStatus.locked => const Color(0xFFDDD2FB),
    };

    return Positioned(
      left: cx - 54 * scale,
      top: cy - 42 * scale,
      width: 108 * scale,
      child: GestureDetector(
        key: Key('jelajah_stage_node_${def.stageId}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (stage.status == JelajahStageStatus.active)
                  Container(
                    width: 84 * scale,
                    height: 84 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF7546F8).withValues(alpha: 0.22),
                    ),
                  ),
                Container(
                  width: circleSize,
                  height: circleSize,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFFD54F)
                          : Colors.white,
                      width: (isSelected ? 3.5 : 2.5) * scale,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 10 * scale,
                        offset: Offset(0, 5 * scale),
                      ),
                    ],
                  ),
                  child: Center(child: innerContent),
                ),
                // Badge berapa kali user sudah mengerjakan stage ini
                if (stage.completedCount > 0)
                  Positioned(
                    right: -6 * scale,
                    top: -4 * scale,
                    child: Container(
                      key: Key('jelajah_stage_count_${def.stageId}'),
                      padding: EdgeInsets.symmetric(
                        horizontal: 7 * scale,
                        vertical: 2 * scale,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC93C),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white,
                          width: 1.5 * scale,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4 * scale,
                          ),
                        ],
                      ),
                      child: Text(
                        '${stage.completedCount}x',
                        style: TextStyle(
                          fontSize: 10.5 * scale,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF3E2723),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 5 * scale),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 8 * scale,
                vertical: 3 * scale,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10 * scale),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 4 * scale,
                  ),
                ],
              ),
              child: Text(
                def.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5 * scale,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E1B4B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JelajahStageActionCard extends StatelessWidget {
  const _JelajahStageActionCard({
    required this.stage,
    required this.onStart,
  });

  final JelajahStageState stage;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final def = stage.definition;
    final countText = stage.completedCount > 0
        ? 'Sudah dikerjakan ${stage.completedCount}x • +${def.rewardPoints} Bintang'
        : 'Belum dikerjakan • +${def.rewardPoints} Bintang';

    return Container(
      key: const Key('jelajah_stage_action_card'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C4),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFFE082), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2243309A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Stage ${def.stageNumber} • ${def.title}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  countText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7546F8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 42,
            child: FilledButton(
              key: const Key('jelajah_stage_start_button'),
              onPressed: stage.status == JelajahStageStatus.locked
                  ? null
                  : onStart,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6B4DFF),
                disabledBackgroundColor: const Color(0xFFDDD2FB),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                stage.completedCount > 0 ? 'Main Lagi' : 'Mulai',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoStretchScrollBehavior extends ScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}
