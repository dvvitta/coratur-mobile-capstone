import 'package:flutter/material.dart';

import '../../../core/constants/breakpoints.dart';
import '../models/mission_item.dart';
import '../models/missions_layout_data.dart';
import '../widgets/mission_card.dart';
import '../widgets/missions_header.dart';
import '../widgets/missions_progress_card.dart';
import '../widgets/missions_status_view.dart';
import '../widgets/missions_surprise_banner.dart';

/// Layout Misi untuk tablet dan layar lebar (>= [Breakpoints.expanded]).
///
/// Susunan dua kolom yang memenuhi lebar layar:
/// - kiri: daftar misi dalam grid dua kolom;
/// - kanan: ringkasan progres dan banner kejutan.
class MissionsLandscapeLayout extends StatelessWidget {
  const MissionsLandscapeLayout({
    super.key,
    required this.data,
    required this.actions,
  });

  static const double _wideSidebarWidth = 300;
  static const double _compactSidebarWidth = 264;
  static const double _wideColumnGap = 24;
  static const double _compactColumnGap = 16;
  static const double _gridGap = 16;

  final MissionsLayoutData data;
  final MissionsLayoutActions actions;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < Breakpoints.medium;
    final horizontalPadding = isCompact ? 20.0 : 28.0;
    final sidebarWidth = isCompact ? _compactSidebarWidth : _wideSidebarWidth;
    final columnGap = isCompact ? _compactColumnGap : _wideColumnGap;

    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(overscroll: false),
      child: ListView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          12,
          horizontalPadding,
          0,
        ),
        children: [
          MissionsHeader(
            onBack: actions.onBack,
            subtitle: 'Selesaikan misi hari ini dan kumpulkan bintang!',
          ),
          const SizedBox(height: 18),
          if (!data.hasContent)
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: MissionsStatusView(data: data, onRetry: actions.onRetry),
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildMissionGrid()),
                SizedBox(width: columnGap),
                SizedBox(
                  width: sidebarWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MissionsProgressCard(
                        completedCount: data.completedCount,
                        totalCount: data.totalCount,
                        earnedPoints: data.earnedPoints,
                      ),
                      const SizedBox(height: 16),
                      const MissionsSurpriseBanner(),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Menyusun misi dua per baris supaya kartu tidak terlalu panjang.
  Widget _buildMissionGrid() {
    return Column(
      children: [
        for (var index = 0; index < data.missions.length; index += 2) ...[
          if (index > 0) const SizedBox(height: _gridGap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildCard(index)),
                const SizedBox(width: _gridGap),
                Expanded(
                  child: index + 1 < data.missions.length
                      ? _buildCard(index + 1)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCard(int index) {
    final MissionItem mission = data.missions[index];
    return MissionCard(
      key: Key('mission_item_${mission.id}'),
      mission: mission,
      backgroundColor: MissionsPalette.backgroundAt(index),
      borderColor: MissionsPalette.borderAt(index),
      onAction: () => actions.onOpenMission(mission),
    );
  }
}
