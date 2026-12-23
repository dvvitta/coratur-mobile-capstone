import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sketchoo/features/jelajah/models/jelajah_stage_models.dart';
import 'package:sketchoo/features/jelajah/screens/hitung_hewan_screen.dart';
import 'package:sketchoo/features/jelajah/screens/jelajah_stage_level_screen.dart';
import 'package:sketchoo/features/jelajah/screens/kenali_huruf_screen.dart';
import 'package:sketchoo/features/jelajah/services/jelajah_progress_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('HitungHewanScreen renders 2-column landscape layout on phone and tablet', (
    tester,
  ) async {
    for (final size in const [Size(844, 390), Size(1024, 768)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: HitungHewanScreen(key: ValueKey('hh_$size'))),
      );
      await tester.pumpAndSettle();

      final bgRect = tester.getRect(find.byKey(const Key('hitung_hewan_background')));
      final panelRect = tester.getRect(find.byKey(const Key('hitung_hewan_answer_5')));
      expect(panelRect.left, greaterThan(bgRect.left));
      expect(panelRect.bottom, lessThanOrEqualTo(size.height));
      expect(find.byKey(const Key('hitung_hewan_instruction')), findsOneWidget);
      expect(find.byKey(const Key('hitung_hewan_back_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('hitung_hewan_answer_5')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hitung_hewan_result_popup')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('KenaliHurufScreen renders 2-column landscape layout without overflow', (
    tester,
  ) async {
    for (final size in const [Size(844, 390), Size(1024, 768)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: KenaliHurufScreen(
            key: ValueKey('kh_$size'),
            visualAnimationTest: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final optionA = tester.getRect(find.byKey(const Key('kenali_huruf_option_A')));
      final optionB = tester.getRect(find.byKey(const Key('kenali_huruf_option_B')));
      final optionC = tester.getRect(find.byKey(const Key('kenali_huruf_option_C')));
      expect(optionA.bottom, lessThanOrEqualTo(size.height));
      expect(optionB.left, greaterThan(optionA.right));
      expect(optionC.left, greaterThan(optionB.right));
      expect(find.byKey(const Key('kenali_huruf_speak')), findsOneWidget);
      expect(find.byKey(const Key('kenali_huruf_back')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('JelajahStageLevelScreen renders cleanly in phone landscape', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: JelajahStageLevelScreen(
          feature: JelajahFeatureKind.hitungHewan,
          progressService: JelajahProgressService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hitung Hewan'), findsOneWidget);
    expect(find.text('Bebek di Kolam'), findsOneWidget);
    expect(find.byKey(const Key('jelajah_stage_start_button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
