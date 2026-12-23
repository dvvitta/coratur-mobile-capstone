import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../missions/models/mission_item.dart';
import '../../missions/repositories/mission_repository.dart';
import '../../missions/utils/mission_navigator.dart';
import '../../profile/models/profile_photo.dart';
import '../../profile/models/progress_summary.dart';
import '../../profile/repositories/progress_repository.dart';
import '../../profile/services/profile_photo_service.dart';
import '../layouts/home_landscape_layout.dart';
import '../layouts/home_phone_landscape_layout.dart';
import '../layouts/home_portrait_layout.dart';
import '../models/home_layout_data.dart';
import '../widgets/home_background.dart';
import '../widgets/home_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.userName = 'Arka',
    this.profilePhoto,
    this.missionRepository = const MockMissionRepository(),
    this.progressRepository,
    this.isEmbedded = false,
  });

  final String userName;
  final ProfilePhoto? profilePhoto;
  final MissionRepository missionRepository;
  final ProgressRepository? progressRepository;
  final bool isEmbedded;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<MissionItem> _missions = const [];
  var _missionsLoading = true;
  ProfilePhoto? _localPhoto;
  ProgressSummary? _summary;

  @override
  void initState() {
    super.initState();
    _loadMissions();
    _loadProgress();
    if (widget.profilePhoto == null) {
      ProfilePhotoService().load().then((p) {
        if (mounted && p != null) setState(() => _localPhoto = p);
      });
    }
  }

  ProfilePhoto? get _effectivePhoto => widget.profilePhoto ?? _localPhoto;

  Future<void> _loadProgress() async {
    final repo = widget.progressRepository;
    if (repo == null) return;
    try {
      final summary = await repo.fetchSummary();
      if (!mounted) return;
      setState(() => _summary = summary);
    } on Object {
      // Abaikan kegagalan ringan; tetap tampilkan nilai default.
    }
  }

  Future<void> _refreshHome() => Future.wait([_loadMissions(), _loadProgress()]);

  Future<void> _loadMissions() async {
    try {
      final missions = await widget.missionRepository.fetchMissions();
      if (!mounted) return;
      setState(() {
        _missions = missions;
        _missionsLoading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _missionsLoading = false;
      });
    }
  }

  void _onNotification() {
    Navigator.of(context).pushNamed(AppRoutes.notifications);
  }

  Future<void> _onOpenMissions() async {
    await Navigator.of(context).pushNamed(AppRoutes.missions);
    await _refreshHome();
  }

  Future<void> _onOpenMission(MissionItem mission) async {
    await openMissionTask(
      context,
      mission,
      onReturned: _refreshHome,
    );
  }

  Future<void> _onOpenSketchChallenge() async {
    await Navigator.of(context).pushNamed(AppRoutes.sketchChallengeLevels);
    await _refreshHome();
  }

  Future<void> _onOpenJelajahCilik() async {
    await Navigator.of(context).pushNamed(AppRoutes.jelajahCilik);
    await _refreshHome();
  }

  Future<void> _onOpenSketchToStory() async {
    await Navigator.of(context).pushNamed(AppRoutes.sketchToStory);
    await _refreshHome();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFF8F7FF),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: HomeBackground.baseColor,
        extendBody: !widget.isEmbedded,
        bottomNavigationBar: widget.isEmbedded
            ? null
            : HomeBottomNav(
                onHistoryTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.history),
                onProfileTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.profile),
              ),
        body: HomeBackground(
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final data = HomeLayoutData(
                  userName: widget.userName,
                  profilePhoto: _effectivePhoto,
                  missions: _missions,
                  missionsLoading: _missionsLoading,
                  level: _summary?.level ?? 1,
                  stars: _summary?.totalPoints ?? 0,
                  levelProgress: _summary?.levelProgress ?? 0.0,
                );
                final actions = HomeLayoutActions(
                  onNotification: _onNotification,
                  onSeeAllMissions: _onOpenMissions,
                  onOpenMission: _onOpenMission,
                  onSketchChallenge: _onOpenSketchChallenge,
                  onJelajahCilik: _onOpenJelajahCilik,
                  onSketchToStory: _onOpenSketchToStory,
                );

                switch (resolveAppLayoutMode(constraints.biggest)) {
                  case AppLayoutMode.portrait:
                    return HomePortraitLayout(
                      key: const Key('home_portrait_layout'),
                      data: data,
                      actions: actions,
                    );
                  case AppLayoutMode.phoneLandscape:
                    return HomePhoneLandscapeLayout(
                      key: const Key('home_phone_landscape_layout'),
                      data: data,
                      actions: actions,
                    );
                  case AppLayoutMode.tabletLandscape:
                    return HomeLandscapeLayout(
                      key: const Key('home_tablet_landscape_layout'),
                      data: data,
                      actions: actions,
                    );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
