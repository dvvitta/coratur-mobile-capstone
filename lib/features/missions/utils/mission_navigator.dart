import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import '../models/mission_item.dart';

/// Menentukan rute aktivitas berdasarkan `activityType` dan metadata misi.
String resolveMissionRoute(MissionItem mission) {
  // Misi satu game langsung membuka peta stage game itu.
  if (mission.game != null) return AppRoutes.jelajahStageLevels;
  switch (mission.activityType) {
    case 'sketch_challenge':
      return AppRoutes.sketchChallengeLevels;
    case 'explore':
      return AppRoutes.jelajahCilik;
    case 'story':
      return AppRoutes.sketchToStory;
    default:
      final text = '${mission.category} ${mission.title}'.toLowerCase();
      if (text.contains('cerita') || text.contains('story')) {
        return AppRoutes.sketchToStory;
      }
      if (text.contains('jelajah') ||
          text.contains('hitung') ||
          text.contains('huruf') ||
          text.contains('permainan') ||
          text.contains('baca')) {
        return AppRoutes.jelajahCilik;
      }
      return AppRoutes.sketchChallengeLevels;
  }
}

/// Membuka aktivitas yang sesuai dengan [mission], lalu memanggil [onReturned]
/// saat pengguna kembali agar progres misi langsung disegarkan dari backend.
Future<void> openMissionTask(
  BuildContext context,
  MissionItem mission, {
  Future<void> Function()? onReturned,
}) async {
  if (mission.isCompleted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Misi "${mission.title}" sudah selesai! 🎉'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    return;
  }

  final route = resolveMissionRoute(mission);
  await Navigator.of(context).pushNamed(route, arguments: mission.game);
  if (onReturned != null) {
    await onReturned();
  }
}
