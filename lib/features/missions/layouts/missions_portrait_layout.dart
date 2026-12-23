import 'package:flutter/material.dart';

import '../../../core/constants/breakpoints.dart';
import '../models/missions_layout_data.dart';
import '../widgets/mission_card.dart';
import '../widgets/missions_header.dart';
import '../widgets/missions_progress_card.dart';
import '../widgets/missions_status_view.dart';
import '../widgets/missions_surprise_banner.dart';

/// Layout Misi untuk ponsel: satu kolom selebar [Breakpoints.compact].
class MissionsPortraitLayout extends StatelessWidget {
  const MissionsPortraitLayout({
    super.key,
    required this.data,
    required this.actions,
  });

  final MissionsLayoutData data;
  final MissionsLayoutActions actions;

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
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              const SizedBox(height: 12),
              MissionsHeader(onBack: actions.onBack),
              const SizedBox(height: 16),
              if (!data.hasContent)
                MissionsStatusView(data: data, onRetry: actions.onRetry)
              else ...[
                MissionsProgressCard(
                  completedCount: data.completedCount,
                  totalCount: data.totalCount,
                  earnedPoints: data.earnedPoints,
                ),
                const SizedBox(height: 20),
                ...data.missions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final mission = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: MissionCard(
                      key: Key('mission_item_${mission.id}'),
                      mission: mission,
                      backgroundColor: MissionsPalette.backgroundAt(index),
                      borderColor: MissionsPalette.borderAt(index),
                      onAction: () => actions.onOpenMission(mission),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                const MissionsSurpriseBanner(),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
