import 'package:flutter/material.dart';

import '../models/home_layout_data.dart';
import '../widgets/home_adventure_card.dart';
import '../widgets/home_header.dart';
import '../widgets/home_learning_section.dart';
import '../widgets/home_level_badge.dart';
import '../widgets/home_missions_section.dart';
import '../widgets/home_sketch_to_story_banner.dart';

/// Layout Home khusus HP yang diputar ke landscape.
///
/// Urutan konten utama sama seperti portrait: banner petualangan di atas,
/// dua kartu belajar, lalu banner Sketch-to-Story. Semua elemen dan sidebar
/// misi dibuat ringkas agar proporsional dengan tinggi layar HP landscape.
class HomePhoneLandscapeLayout extends StatelessWidget {
  const HomePhoneLandscapeLayout({
    super.key,
    required this.data,
    required this.actions,
  });

  final HomeLayoutData data;
  final HomeLayoutActions actions;

  static const double _compactSidebarWidth = 244;
  static const double _wideSidebarWidth = 276;
  static const double _columnGap = 14;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth >= 840 ? 20.0 : 16.0;
    final sidebarWidth = screenWidth >= 840
        ? _wideSidebarWidth
        : _compactSidebarWidth;

    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(overscroll: false),
      child: ListView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          HomeHeader(
            userName: data.userName,
            profilePhoto: data.profilePhoto,
            onNotification: actions.onNotification,
            subtitle: 'Yuk lanjut belajar dan berpetualang hari ini!',
            trailing: HomeLevelBadge(
              level: data.level,
              stars: data.stars,
              progress: data.levelProgress,
              compact: true,
            ),
            compact: true,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              4,
              horizontalPadding,
              0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildMainColumn()),
                const SizedBox(width: _columnGap),
                SizedBox(
                  width: sidebarWidth,
                  child: HomeMissionsSection(
                    missions: data.missions,
                    loading: data.missionsLoading,
                    onSeeAll: actions.onSeeAllMissions,
                    onOpenMission: actions.onOpenMission,
                    compact: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 92),
        ],
      ),
    );
  }

  Widget _buildMainColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeAdventureCard(aspectRatio: 4.8, compact: true),
        const SizedBox(height: 12),
        HomeLearningSection(
          imageAspectRatio: 2.9,
          compact: true,
          onSketchChallengeTap: actions.onSketchChallenge,
          onJelajahCilikTap: actions.onJelajahCilik,
        ),
        const SizedBox(height: 12),
        HomeSketchToStoryBanner(onTap: actions.onSketchToStory, compact: true),
      ],
    );
  }
}
