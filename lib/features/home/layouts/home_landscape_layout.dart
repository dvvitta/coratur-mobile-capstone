import 'package:flutter/material.dart';

import '../../../core/constants/breakpoints.dart';
import '../models/home_layout_data.dart';
import '../widgets/home_adventure_card.dart';
import '../widgets/home_header.dart';
import '../widgets/home_learning_section.dart';
import '../widgets/home_level_badge.dart';
import '../widgets/home_missions_section.dart';
import '../widgets/home_sketch_to_story_banner.dart';

/// Layout Home untuk tablet dan layar lebar (lebar >= [Breakpoints.expanded]).
///
/// Ponsel yang diputar tidak memakai layout ini agar target sentuh tetap
/// besar. Susunannya dua kolom yang memenuhi lebar layar:
/// - kiri: banner petualangan + dua kartu belajar + banner Sketch-to-Story
///   (urutan konten sama seperti portrait);
/// - kanan: sidebar daftar misi.
///
/// Header menampilkan sapaan, tagline, ringkasan level/bintang, dan tombol
/// notifikasi.
class HomeLandscapeLayout extends StatelessWidget {
  const HomeLandscapeLayout({
    super.key,
    required this.data,
    required this.actions,
  });

  static const double _wideSidebarWidth = 300;
  static const double _compactSidebarWidth = 264;
  static const double _wideColumnGap = 24;
  static const double _compactColumnGap = 16;

  /// Rasio ilustrasi kartu belajar di landscape. Lebih lebar daripada
  /// portrait supaya tinggi kartu lebih ringkas tanpa mengurangi lebarnya.
  static const double _cardImageAspectRatio = 2.1;

  final HomeLayoutData data;
  final HomeLayoutActions actions;

  @override
  Widget build(BuildContext context) {
    // Ponsel landscape tetap memakai dua kolom, tetapi sidebar dan jarak
    // antar-kolom dipersempit agar konten utama tidak terjepit.
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < Breakpoints.medium;
    final horizontalPadding = isCompact ? 20.0 : 28.0;
    final sidebarWidth = isCompact ? _compactSidebarWidth : _wideSidebarWidth;
    final columnGap = isCompact ? _compactColumnGap : _wideColumnGap;

    // Layar lebar dipakai penuh dari tepi kiri ke tepi kanan tanpa jarak
    // kosong di tengah; yang dikecilkan hanya tinggi kartu dan banner.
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
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              10,
              horizontalPadding,
              0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildMainColumn()),
                SizedBox(width: columnGap),
                SizedBox(width: sidebarWidth, child: _buildMissionsSidebar()),
              ],
            ),
          ),
          const SizedBox(height: 104),
        ],
      ),
    );
  }

  Widget _buildMainColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeAdventureCard(),
        const SizedBox(height: 18),
        HomeLearningSection(
          imageAspectRatio: _cardImageAspectRatio,
          onSketchChallengeTap: actions.onSketchChallenge,
          onJelajahCilikTap: actions.onJelajahCilik,
        ),
        const SizedBox(height: 16),
        HomeSketchToStoryBanner(onTap: actions.onSketchToStory, large: true),
      ],
    );
  }

  Widget _buildMissionsSidebar() {
    return HomeMissionsSection(
      missions: data.missions,
      loading: data.missionsLoading,
      onSeeAll: actions.onSeeAllMissions,
      onOpenMission: actions.onOpenMission,
    );
  }
}
