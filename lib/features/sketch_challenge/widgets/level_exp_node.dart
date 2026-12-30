import 'package:flutter/material.dart';

import '../../profile/models/progress_summary.dart';

/// Akhir jalur level: level EXP anak dengan cincin kemajuannya.
class LevelExpNode extends StatelessWidget {
  const LevelExpNode({
    super.key,
    required this.xRatio,
    required this.yRatio,
    required this.screenWidth,
    required this.contentHeight,
    required this.summary,
    this.scale = 1.0,
  });

  final double xRatio;
  final double yRatio;
  final double screenWidth;
  final double contentHeight;

  /// Null selama belum dimuat atau tidak tersedia.
  final ProgressSummary? summary;

  /// Ukuran visual node. Portrait memakai 1.0; landscape lebih besar.
  final double scale;

  static const _size = 84.0;

  void _showDetail(BuildContext context) {
    final summary = this.summary;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            summary == null
                ? 'Main terus untuk mengumpulkan EXP dan naik level!'
                : 'Kamu punya ${summary.totalPoints} EXP. '
                      '${summary.remainingPointsForNextLevel} EXP lagi '
                      'ke Level ${summary.level + 1}!',
          ),
          backgroundColor: const Color(0xFF6B4DFF),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final size = _size * scale;
    return Positioned(
      left: xRatio * screenWidth - size / 2,
      top: yRatio * contentHeight - size / 2,
      child: GestureDetector(
        key: const Key('level_exp_node'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _showDetail(context),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0x384C279E),
                blurRadius: 12 * scale,
                offset: Offset(0, 6 * scale),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: size - 10 * scale,
                child: CircularProgressIndicator(
                  value: summary?.levelProgress ?? 0,
                  strokeWidth: 7 * scale,
                  strokeCap: StrokeCap.round,
                  backgroundColor: const Color(0xFFE9E3FA),
                  color: const Color(0xFF7C4DFF),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    summary == null ? 'EXP' : 'Level',
                    style: TextStyle(
                      fontSize: (summary == null ? 17 : 12) * scale,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF6B558B),
                      height: 1.1,
                    ),
                  ),
                  if (summary case final summary?)
                    Text(
                      '${summary.level}',
                      style: TextStyle(
                        fontSize: 26 * scale,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF4C279E),
                        height: 1.05,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
