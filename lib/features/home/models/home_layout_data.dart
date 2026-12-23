import 'package:flutter/foundation.dart';

import '../../missions/models/mission_item.dart';
import '../../profile/models/profile_photo.dart';

/// Data bersama yang dipakai layout portrait maupun landscape Home.
class HomeLayoutData {
  const HomeLayoutData({
    required this.userName,
    required this.profilePhoto,
    required this.missions,
    required this.missionsLoading,
    this.level = 1,
    this.stars = 0,
    this.levelProgress = 0.0,
  });

  final String userName;
  final ProfilePhoto? profilePhoto;
  final List<MissionItem> missions;
  final bool missionsLoading;
  final int level;
  final int stars;
  final double levelProgress;
}

/// Aksi/interaksi bersama yang dipakai layout portrait maupun landscape Home.
class HomeLayoutActions {
  const HomeLayoutActions({
    required this.onNotification,
    required this.onSeeAllMissions,
    required this.onOpenMission,
    required this.onSketchChallenge,
    required this.onJelajahCilik,
    required this.onSketchToStory,
  });

  final VoidCallback onNotification;
  final VoidCallback onSeeAllMissions;
  final ValueChanged<MissionItem> onOpenMission;
  final VoidCallback onSketchChallenge;
  final VoidCallback onJelajahCilik;
  final VoidCallback onSketchToStory;
}
