import 'package:flutter/material.dart';

import '../models/missions_layout_data.dart';
import '../widgets/mission_card.dart';
import '../widgets/missions_header.dart';
import '../widgets/missions_progress_card.dart';
import '../widgets/missions_status_view.dart';
import '../widgets/missions_surprise_banner.dart';

/// Layout Misi untuk HP yang diputar ke landscape.
///
/// Daftar misi tetap satu kolom agar kartu tidak terjepit, sementara ringkasan
/// progres dan banner kejutan dipindah ke sidebar kanan yang lebih ramping.
class MissionsPhoneLandscapeLayout extends StatelessWidget {
  const MissionsPhoneLandscapeLayout({
    super.key,
    required this.data,
    required this.actions,
  });

  final MissionsLayoutData data;
  final MissionsLayoutActions actions;

  static const double _compactSidebarWidth = 212;
  static const double _wideSidebarWidth = 240;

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
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          6,
          horizontalPadding,
          0,
        ),
        children: [
          MissionsHeader(
            onBack: actions.onBack,
            subtitle: 'Selesaikan misi hari ini dan kumpulkan bintang!',
            compact: true,
          ),
          const SizedBox(height: 10),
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
                Expanded(child: _buildMissionList()),
                const SizedBox(width: 12),
                SizedBox(
                  width: sidebarWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MissionsProgressCard(
                        completedCount: data.completedCount,
                        totalCount: data.totalCount,
                        earnedPoints: data.earnedPoints,
                        compact: true,
                      ),
                      const SizedBox(height: 10),
                      const MissionsSurpriseBanner(compact: true),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMissionList() {
    return Column(
      children: [
        for (var index = 0; index < data.missions.length; index++) ...[
          if (index > 0) const SizedBox(height: 8),
          MissionCard(
            key: Key('mission_item_${data.missions[index].id}'),
            mission: data.missions[index],
            backgroundColor: MissionsPalette.backgroundAt(index),
            borderColor: MissionsPalette.borderAt(index),
            compact: true,
            onAction: () => actions.onOpenMission(data.missions[index]),
          ),
        ],
      ],
    );
  }
}
