import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sketchoo/features/jelajah/models/jelajah_stage_models.dart';
import 'package:sketchoo/features/jelajah/screens/hitung_hewan_screen.dart';
import 'package:sketchoo/features/jelajah/screens/jelajah_stage_level_screen.dart';
import 'package:sketchoo/features/jelajah/services/jelajah_progress_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'JelajahStageLevelScreen displays stage counts, unlocks next stage, and records completion',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final service = JelajahProgressService();
      await service.recordStageCompletion(
        feature: JelajahFeatureKind.hitungHewan,
        stageId: 'bebek',
      );
      await service.recordStageCompletion(
        feature: JelajahFeatureKind.hitungHewan,
        stageId: 'bebek',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: JelajahStageLevelScreen(
            feature: JelajahFeatureKind.hitungHewan,
            progressService: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Stage 1 (bebek) shows 2x completion badge, Stage 2 (kucing) is active & selected
      expect(find.byKey(const Key('jelajah_stage_count_bebek')), findsOneWidget);
      expect(find.text('2x'), findsOneWidget);
      expect(find.text('1/4 Selesai'), findsOneWidget);
      expect(find.text('2x Main'), findsOneWidget);
      expect(find.text('Stage 2 • Kucing Lucu'), findsOneWidget);

      // Tapping locked Stage 3 shows snackbar
      await tester.tap(find.byKey(const Key('jelajah_stage_node_ikan')));
      await tester.pump();
      expect(
        find.text('Stage ini masih terkunci! Selesaikan stage sebelumnya dulu ya.'),
        findsOneWidget,
      );

      // Tapping Start opens HitungHewanScreen on Stage 2 (kucing: 2)
      await tester.tap(find.byKey(const Key('jelajah_stage_start_button')));
      await tester.pumpAndSettle();
      expect(find.byType(HitungHewanScreen), findsOneWidget);

      // Answer Stage 2 correctly -> tap Lanjut -> pop back -> Kucing shows 1x
      await tester.tap(find.byKey(const Key('hitung_hewan_answer_2')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('hitung_hewan_result_action_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('hitung_hewan_back_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('jelajah_stage_count_kucing')), findsOneWidget);
      expect(find.text('1x'), findsOneWidget);
      expect(find.text('2/4 Selesai'), findsOneWidget);
      expect(find.text('3x Main'), findsOneWidget);
    },
  );

  testWidgets('JelajahStageLevelScreen renders cleanly in landscape', (tester) async {
    tester.view.physicalSize = const Size(1024, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: JelajahStageLevelScreen(
          feature: JelajahFeatureKind.kenaliHuruf,
          progressService: JelajahProgressService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kenali Huruf'), findsOneWidget);
    expect(find.text('Huruf A • Apel'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
