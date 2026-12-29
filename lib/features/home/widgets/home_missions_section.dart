import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../missions/models/mission_item.dart';

class HomeMissionsSection extends StatelessWidget {
  const HomeMissionsSection({
    super.key,
    required this.missions,
    required this.loading,
    required this.onSeeAll,
    required this.onOpenMission,
    this.compact = false,
  });

  final List<MissionItem> missions;
  final bool loading;
  final VoidCallback onSeeAll;
  final ValueChanged<MissionItem> onOpenMission;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final completedCount = missions
        .where((mission) => mission.isCompleted)
        .length;
    final progress = missions.isEmpty ? 0.0 : completedCount / missions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: compact ? 32 : 46,
              height: compact ? 32 : 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFF6D6), Color(0xFFFFE49B)],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1AFFB800),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  AssetPaths.star,
                  width: compact ? 18 : 26,
                  height: compact ? 18 : 26,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.star_rounded,
                    color: const Color(0xFFFFB800),
                    size: compact ? 18 : 26,
                  ),
                ),
              ),
            ),
            SizedBox(width: compact ? 8 : 12),
            Expanded(
              child: Text(
                'Misi',
                style: TextStyle(
                  fontSize: compact ? 16 : 22,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF19162F),
                  letterSpacing: -0.6,
                ),
              ),
            ),
            GestureDetector(
              key: const Key('home_see_all_missions'),
              behavior: HitTestBehavior.opaque,
              onTap: onSeeAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lihat semua',
                    style: TextStyle(
                      fontSize: compact ? 12 : 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF7042F5),
                    ),
                  ),
                  SizedBox(width: compact ? 2 : 6),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 10 : 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              Container(
                height: compact ? 5 : 7,
                color: const Color(0xFFE9E3FA),
              ),
              FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  height: compact ? 5 : 7,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFA78BFA), Color(0xFF7042F5)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 10 : 16),
        _buildList(context),
      ],
    );
  }

  Widget _buildList(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 64,
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
        ),
      );
    }

    final preview = missions.take(3).toList();
    if (preview.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Text(
          'Belum ada misi hari ini.',
          style: TextStyle(fontSize: 13, color: Color(0xFFA19DB3)),
        ),
      );
    }

    return Column(
      children: [
        for (var index = 0; index < preview.length; index++) ...[
          if (index > 0) SizedBox(height: compact ? 8 : 12),
          if (preview[index].status == MissionStatus.completed)
            HomeMissionDoneCard(mission: preview[index], compact: compact)
          else if (preview[index].status == MissionStatus.inProgress)
            HomeMissionColorsCard(
              mission: preview[index],
              compact: compact,
              onTap: () => onOpenMission(preview[index]),
            )
          else
            HomeMissionAppleCard(
              mission: preview[index],
              compact: compact,
              onTap: () => onOpenMission(preview[index]),
            ),
        ],
      ],
    );
  }
}

class HomeMissionAppleCard extends StatelessWidget {
  const HomeMissionAppleCard({
    super.key,
    required this.mission,
    required this.onTap,
    this.compact = false,
  });

  final MissionItem mission;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _MissionTile(
      mission: mission,
      iconBackground: const Color(0xFFFFF5E0),
      iconSize: compact ? 22 : 34,
      compact: compact,
      subtitle: _MissionSubtitle(mission: mission, compact: compact),
      trailing: _PlayButton(onTap: onTap, compact: compact),
    );
  }
}

class HomeMissionColorsCard extends StatelessWidget {
  const HomeMissionColorsCard({
    super.key,
    required this.mission,
    required this.onTap,
    this.compact = false,
  });

  final MissionItem mission;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _MissionTile(
      mission: mission,
      iconBackground: const Color(0xFFF1ECFF),
      iconSize: compact ? 22 : 34,
      compact: compact,
      subtitle: _MissionSubtitle(mission: mission, compact: compact),
      belowSubtitle: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  Container(height: 5, color: const Color(0xFFE9E3FA)),
                  FractionallySizedBox(
                    widthFactor: mission.progressRatio,
                    child: Container(
                      height: 5,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFA78BFA), Color(0xFF7042F5)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${mission.currentProgress}/${mission.totalProgress}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF77758A),
            ),
          ),
        ],
      ),
      trailing: _PlayButton(onTap: onTap, compact: compact),
    );
  }
}

class HomeMissionDoneCard extends StatelessWidget {
  const HomeMissionDoneCard({
    super.key,
    required this.mission,
    this.compact = false,
  });

  final MissionItem mission;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final badgeSize = compact ? 32.0 : 46.0;
    return _MissionTile(
      mission: mission,
      iconBackground: const Color(0xFFE7FAEE),
      iconSize: compact ? 22 : 34,
      compact: compact,
      subtitle: Text(
        '${mission.category} • Selesai · +${mission.reward}',
        style: TextStyle(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF16A34A),
        ),
      ),
      trailing: Container(
        width: badgeSize,
        height: badgeSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4ADE80), Color(0xFF16A34A)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4016A34A),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: compact ? 18 : 26,
        ),
      ),
    );
  }
}

class _MissionTile extends StatelessWidget {
  const _MissionTile({
    required this.mission,
    required this.iconBackground,
    required this.iconSize,
    required this.subtitle,
    required this.trailing,
    this.belowSubtitle,
    this.compact = false,
  });

  final MissionItem mission;
  final Color iconBackground;
  final double iconSize;
  final Widget subtitle;
  final Widget trailing;
  final Widget? belowSubtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final iconBoxSize = compact ? 38.0 : 54.0;
    return GlassSurface(
      radius: compact ? 16 : 24,
      blur: 16,
      tint: const Color(0xBFFFFFFF),
      borderColor: const Color(0xE6FFFFFF),
      padding: compact
          ? const EdgeInsets.fromLTRB(10, 8, 10, 8)
          : const EdgeInsets.fromLTRB(14, 12, 14, 12),
      shadows: const [
        BoxShadow(
          color: Color(0x0F7042F5),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
      child: Row(
        children: [
          Container(
            width: iconBoxSize,
            height: iconBoxSize,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(compact ? 12 : 18),
            ),
            clipBehavior: Clip.antiAlias,
            child: Center(
              child: Image.asset(
                mission.iconPath,
                // Gambar game berupa ilustrasi lebar, jadi memenuhi kotaknya.
                width: mission.game == null ? iconSize : iconBoxSize,
                height: mission.game == null ? iconSize : iconBoxSize,
                fit: mission.game == null ? BoxFit.contain : BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(
                  Icons.brush_rounded,
                  size: compact ? 20 : 26,
                  color: const Color(0xFF7042F5),
                ),
              ),
            ),
          ),
          SizedBox(width: compact ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mission.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 12.5 : 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF19162F),
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: compact ? 2 : 4),
                subtitle,
                if (belowSubtitle != null) ...[
                  SizedBox(height: compact ? 6 : 8),
                  belowSubtitle!,
                ],
              ],
            ),
          ),
          SizedBox(width: compact ? 8 : 10),
          trailing,
        ],
      ),
    );
  }
}

class _MissionSubtitle extends StatelessWidget {
  const _MissionSubtitle({required this.mission, this.compact = false});

  final MissionItem mission;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '${mission.category} • ',
        style: TextStyle(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF77758A),
        ),
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Image.asset(
              AssetPaths.star,
              width: compact ? 12 : 15,
              height: compact ? 12 : 15,
              fit: BoxFit.contain,
            ),
          ),
          TextSpan(
            text: ' +${mission.reward}',
            style: TextStyle(
              fontSize: compact ? 11.5 : 12.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF5835D5),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.onTap, this.compact = false});

  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 32.0 : 46.0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8B5CF6), Color(0xFF6D3FE0)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x527042F5),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          Icons.play_arrow_rounded,
          color: Colors.white,
          size: compact ? 18 : 26,
        ),
      ),
    );
  }
}
