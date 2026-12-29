import '../../../core/constants/asset_paths.dart';
import '../../jelajah/models/jelajah_stage_models.dart';
import '../models/mission_item.dart';

abstract interface class MissionRepository {
  Future<List<MissionItem>> fetchMissions();
}

class MockMissionRepository implements MissionRepository {
  const MockMissionRepository();

  @override
  Future<List<MissionItem>> fetchMissions() async {
    return const [
      MissionItem(
        id: 'mission_1',
        title: 'Selesaikan 1 gambar',
        category: 'Sketch Challenge',
        currentProgress: 0,
        totalProgress: 1,
        reward: 20,
        status: MissionStatus.notStarted,
        iconPath: AssetPaths.missionPalette,
        activityType: 'sketch_challenge',
      ),
      MissionItem(
        id: 'mission_2',
        title: 'Tebak 3 huruf',
        category: 'Kenali Huruf',
        currentProgress: 3,
        totalProgress: 3,
        reward: 20,
        status: MissionStatus.completed,
        iconPath: AssetPaths.jelajahKenaliHuruf,
        actionLabel: 'Selesai',
        activityType: 'explore',
        game: JelajahFeatureKind.kenaliHuruf,
      ),
      MissionItem(
        id: 'mission_3',
        title: 'Buat 1 cerita dari gambarmu',
        category: 'Sketch-to-Story',
        currentProgress: 0,
        totalProgress: 1,
        reward: 30,
        status: MissionStatus.notStarted,
        iconPath: AssetPaths.missionStory,
        activityType: 'story',
      ),
      MissionItem(
        id: 'mission_4',
        title: 'Susun 2 puzzle',
        category: 'Susun Gambar',
        currentProgress: 1,
        totalProgress: 2,
        reward: 20,
        status: MissionStatus.inProgress,
        iconPath: AssetPaths.jelajahSusunGambar,
        actionLabel: 'Lanjut',
        activityType: 'explore',
        game: JelajahFeatureKind.susunGambar,
      ),
    ];
  }
}
