import 'package:flutter/material.dart';

import '../../../core/constants/breakpoints.dart';
import '../models/home_layout_data.dart';
import '../widgets/home_adventure_card.dart';
import '../widgets/home_header.dart';
import '../widgets/home_learning_section.dart';
import '../widgets/home_missions_section.dart';
import '../widgets/home_sketch_to_story_banner.dart';

/// Layout Home untuk layar portrait (lebar < [Breakpoints.expanded]).
///
/// Susunannya satu kolom: banner petualangan, dua kartu belajar, banner
/// Sketch-to-Story lebar, lalu daftar misi.
class HomePortraitLayout extends StatelessWidget {
  const HomePortraitLayout({
    super.key,
    required this.data,
    required this.actions,
  });

  final HomeLayoutData data;
  final HomeLayoutActions actions;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.compact),
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(overscroll: false),
          child: ListView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              HomeHeader(
                userName: data.userName,
                profilePhoto: data.profilePhoto,
                onNotification: actions.onNotification,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const HomeAdventureCard(),
                    const SizedBox(height: 28),
                    HomeLearningSection(
                      onSketchChallengeTap: actions.onSketchChallenge,
                      onJelajahCilikTap: actions.onJelajahCilik,
                    ),
                    const SizedBox(height: 20),
                    HomeSketchToStoryBanner(onTap: actions.onSketchToStory),
                    const SizedBox(height: 26),
                    HomeMissionsSection(
                      missions: data.missions,
                      loading: data.missionsLoading,
                      onSeeAll: actions.onSeeAllMissions,
                      onOpenMission: actions.onOpenMission,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 112),
            ],
          ),
        ),
      ),
    );
  }
}
