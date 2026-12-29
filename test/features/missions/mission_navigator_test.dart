import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/core/constants/asset_paths.dart';
import 'package:sketchoo/features/jelajah/models/jelajah_stage_models.dart';
import 'package:sketchoo/features/missions/models/mission_item.dart';
import 'package:sketchoo/features/missions/utils/mission_navigator.dart';

void main() {
  MissionItem buildMission({
    required String activityType,
    String title = 'Misi Uji',
    String category = 'Umum',
    MissionStatus status = MissionStatus.notStarted,
    int currentProgress = 0,
    int totalProgress = 1,
  }) {
    return MissionItem(
      id: 'm1',
      title: title,
      category: category,
      currentProgress: currentProgress,
      totalProgress: totalProgress,
      reward: 20,
      status: status,
      iconPath: AssetPaths.missionApple,
      activityType: activityType,
    );
  }

  test('resolveMissionRoute maps activityType to expected routes', () {
    expect(
      resolveMissionRoute(buildMission(activityType: 'sketch_challenge')),
      AppRoutes.sketchChallengeLevels,
    );
    expect(
      resolveMissionRoute(buildMission(activityType: 'explore')),
      AppRoutes.jelajahCilik,
    );
    expect(
      resolveMissionRoute(buildMission(activityType: 'story')),
      AppRoutes.sketchToStory,
    );
    expect(
      resolveMissionRoute(
        buildMission(activityType: 'mixed', title: 'Selesaikan 3 permainan'),
      ),
      AppRoutes.jelajahCilik,
    );
    expect(
      resolveMissionRoute(
        buildMission(activityType: 'mixed', title: 'Ubah gambar jadi cerita'),
      ),
      AppRoutes.sketchToStory,
    );
  });

  testWidgets('openMissionTask navigates and triggers onReturned when popped', (
    tester,
  ) async {
    var returned = false;
    final mission = buildMission(activityType: 'explore');

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          AppRoutes.jelajahCilik: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Tutup'),
              ),
            ),
          ),
        },
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => openMissionTask(
                context,
                mission,
                onReturned: () async => returned = true,
              ),
              child: const Text('Buka Misi'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Misi'));
    await tester.pumpAndSettle();
    expect(find.text('Tutup'), findsOneWidget);

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(returned, isTrue);
  });

  testWidgets('misi satu game membuka peta stage game itu', (tester) async {
    Object? arguments;
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.jelajahStageLevels) {
            arguments = settings.arguments;
          }
          return MaterialPageRoute(builder: (_) => const Scaffold());
        },
      ),
    );
    openMissionTask(
      tester.element(find.byType(Scaffold)),
      const MissionItem(
        id: 'm1',
        title: 'Susun 2 puzzle',
        category: 'Susun Gambar',
        currentProgress: 0,
        totalProgress: 2,
        reward: 20,
        status: MissionStatus.notStarted,
        iconPath: AssetPaths.missionGames,
        activityType: 'explore',
        game: JelajahFeatureKind.susunGambar,
      ),
    );
    await tester.pumpAndSettle();
    expect(arguments, JelajahFeatureKind.susunGambar);
  });
}
