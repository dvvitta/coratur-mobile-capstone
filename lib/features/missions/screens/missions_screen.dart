import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/responsive/app_layout_mode.dart';
import '../../../core/errors/app_failure.dart';
import '../layouts/missions_landscape_layout.dart';
import '../layouts/missions_phone_landscape_layout.dart';
import '../layouts/missions_portrait_layout.dart';
import '../models/mission_item.dart';
import '../models/missions_layout_data.dart';
import '../repositories/mission_repository.dart';
import '../utils/mission_navigator.dart';

class MissionsScreen extends StatefulWidget {
  const MissionsScreen({
    super.key,
    this.repository = const MockMissionRepository(),
  });

  final MissionRepository repository;

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen> {
  var _loading = true;
  var _requestInFlight = false;
  AppFailure? _failure;
  List<MissionItem> _missions = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_requestInFlight || !mounted) return;
    _requestInFlight = true;
    setState(() {
      _loading = true;
      _failure = null;
    });
    try {
      final missions = await widget.repository.fetchMissions();
      if (!mounted) return;
      setState(() {
        _missions = missions;
        _loading = false;
      });
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _failure = failure;
        _loading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _failure = const AppFailure(
          message: 'Misi gagal dimuat. Coba lagi ya.',
          isRetryable: true,
        );
        _loading = false;
      });
    } finally {
      _requestInFlight = false;
    }
  }

  int get _completedCount => _missions.where((m) => m.isCompleted).length;

  int get _earnedPoints => _missions
      .where((m) => m.isCompleted)
      .fold(0, (total, mission) => total + mission.reward);

  bool get _sessionExpired => _failure?.code == 'UNAUTHENTICATED';

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final data = MissionsLayoutData(
                loading: _loading,
                failure: _failure,
                sessionExpired: _sessionExpired,
                missions: _missions,
                completedCount: _completedCount,
                totalCount: _missions.length,
                earnedPoints: _earnedPoints,
              );
              final actions = MissionsLayoutActions(
                onBack: () => Navigator.of(context).pop(),
                onRetry: _load,
                onOpenMission: (mission) => openMissionTask(
                  context,
                  mission,
                  onReturned: _load,
                ),
              );

              switch (resolveAppLayoutMode(constraints.biggest)) {
                case AppLayoutMode.portrait:
                  return MissionsPortraitLayout(data: data, actions: actions);
                case AppLayoutMode.phoneLandscape:
                  return MissionsPhoneLandscapeLayout(
                    key: const Key('missions_phone_landscape_layout'),
                    data: data,
                    actions: actions,
                  );
                case AppLayoutMode.tabletLandscape:
                  return MissionsLandscapeLayout(
                    key: const Key('missions_tablet_landscape_layout'),
                    data: data,
                    actions: actions,
                  );
              }
            },
          ),
        ),
      ),
    );
  }
}
