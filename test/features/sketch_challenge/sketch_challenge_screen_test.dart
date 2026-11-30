import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:curator/features/sketch_challenge/models/sketch_challenge_models.dart';
import 'package:curator/features/sketch_challenge/repositories/sketch_challenge_complete_repository.dart';
import 'package:curator/features/sketch_challenge/screens/sketch_challenge_screen.dart';
import 'package:curator/features/sketch_challenge/widgets/sketch_drawing_board.dart';

class _FakeCompleteRepository implements SketchChallengeCompleteRepository {
  _FakeCompleteRepository(this.result);

  final SketchCompleteResult result;
  int calls = 0;
  List<SketchTrace>? lastStrokes;

  @override
  Future<SketchCompleteResult> completeLevel({
    required String levelId,
    required int strokeCount,
    required int totalPoints,
    required int durationSeconds,
    required List<SketchTrace> strokes,
    String? artworkImageUrl,
  }) async {
    calls += 1;
    lastStrokes = strokes;
    return result;
  }
}

void main() {
  Widget harness({
    String? promptId,
    SketchChallengeCompleteRepository? repository,
  }) {
    return MaterialApp(
      home: SketchChallengeScreen(
        initialPromptId: promptId,
        completeRepository: repository,
      ),
    );
  }

  Future<void> drawStroke(WidgetTester tester) async {
    final board = find.byType(SketchDrawingBoard);
    final rect = tester.getRect(board);
    await tester.dragFrom(
      Offset(rect.left + 60, rect.top + 120),
      const Offset(90, 70),
    );
    await tester.pump();
  }

  const threeStars = SketchCompleteResult(
    starsEarned: 3,
    scoreAdded: 20,
    totalStars: 40,
    feedbackMessage: 'Sempurna! Semua garis kamu ikuti dengan rapi.',
  );

  const zeroStars = SketchCompleteResult(
    starsEarned: 0,
    scoreAdded: 0,
    totalStars: 20,
    feedbackMessage:
        'Gambarnya belum mengikuti garis putus-putus. Coba lagi ya!',
  );

  testWidgets(
    'menampilkan header, skor bintang, instruksi, canvas, dan palet',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 917);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(harness());

      expect(find.text('Sketch\nChallenge'), findsOneWidget);
      expect(find.text('Skor'), findsOneWidget);
      expect(find.text('1/5'), findsOneWidget); // prompt pertama: Bebek
      expect(find.text('Bebek'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);

      final finish = tester.widget<FilledButton>(
        find.byKey(const Key('sketch_finish_button')),
      );
      expect(finish.onPressed, isNull);
    },
  );

  testWidgets('interaksi menggambar, undo, dan clear canvas bekerja', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;

    final repository = _FakeCompleteRepository(threeStars);
    await tester.pumpWidget(harness(repository: repository));

    await drawStroke(tester);
    await tester.tap(find.byKey(const Key('sketch_undo_button')));
    await tester.pump();

    await drawStroke(tester);
    await tester.tap(find.byKey(const Key('sketch_clear_button')));
    await tester.pump();

    await drawStroke(tester);
    await tester.tap(find.byKey(const Key('sketch_finish_button')));
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
    expect(repository.lastStrokes, isNotEmpty);
    expect(find.text('Hebat!'), findsOneWidget);
    expect(
      find.text('Sempurna! Semua garis kamu ikuti dengan rapi.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'level kucing memuat panduan SVG dan lanjut ke level berikutnya',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 917);
      tester.view.devicePixelRatio = 1;

      final repository = _FakeCompleteRepository(threeStars);
      await tester.pumpWidget(
        harness(promptId: 'kucing', repository: repository),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kucing'), findsOneWidget);
      expect(
        find.text('Ikuti garis putus - putus, gambar\nkucing lucu!'),
        findsOneWidget,
      );

      await drawStroke(tester);
      await tester.tap(find.byKey(const Key('sketch_finish_button')));
      await tester.pumpAndSettle();

      expect(find.text('Hebat!'), findsOneWidget);
      await tester.tap(find.byKey(const Key('result_next_button')));
      await tester.pumpAndSettle();

      // Setelah kucing (index 1) → ikan (index 2)
      expect(find.text('Ikan'), findsOneWidget);
    },
  );

  testWidgets('hasil 0 bintang tidak menampilkan tombol lanjut', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;

    final repository = _FakeCompleteRepository(zeroStars);
    await tester.pumpWidget(harness(repository: repository));

    await drawStroke(tester);
    await tester.tap(find.byKey(const Key('sketch_finish_button')));
    await tester.pumpAndSettle();

    expect(find.text('Belum Tepat'), findsOneWidget);
    expect(find.text('Belum dapat skor'), findsOneWidget);
    expect(find.byKey(const Key('result_next_button')), findsNothing);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('tanpa repository tidak pernah memberi 3 bintang', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());

    await drawStroke(tester);
    await tester.tap(find.byKey(const Key('sketch_finish_button')));
    await tester.pumpAndSettle();

    expect(find.text('Belum Tepat'), findsOneWidget);
    expect(find.byKey(const Key('result_next_button')), findsNothing);
  });
}
