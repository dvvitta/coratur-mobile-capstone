import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sketchoo/features/sketch_challenge/models/sketch_challenge_models.dart';
import 'package:sketchoo/features/sketch_challenge/repositories/sketch_challenge_complete_repository.dart';
import 'package:sketchoo/features/sketch_challenge/screens/sketch_challenge_result_screen.dart';
import 'package:sketchoo/features/sketch_challenge/screens/sketch_challenge_screen.dart';
import 'package:sketchoo/features/sketch_challenge/widgets/instagram_color_bar.dart';
import 'package:sketchoo/features/sketch_challenge/widgets/result_drawing_card.dart';
import 'package:sketchoo/features/sketch_challenge/widgets/sketch_drawing_board.dart';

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

  final uploads = <(String, Uint8List)>[];

  @override
  Future<void> uploadArtwork({
    required String submissionId,
    required Uint8List pngBytes,
  }) async => uploads.add((submissionId, pngBytes));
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

  testWidgets('warna dan kuas terpilih dipakai saat menggambar', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await tester.tap(find.byKey(const ValueKey('ig_color_0_6')));
    await tester.tap(find.byKey(const ValueKey('sketch_brush_Spidol')));
    await tester.pump();
    await drawStroke(tester);

    final board = tester.widget<SketchDrawingBoard>(
      find.byType(SketchDrawingBoard),
    );
    expect(board.lines.single.color, InstagramColorBar.colorPages[0][6]);
    expect(board.lines.single.brush, SketchBrush.marker);
    expect(board.lines.single.strokeWidth, 10);

    // Uji kuas Panah + slider ketebalan + spektrum warna bebas
    await tester.tap(find.byKey(const ValueKey('sketch_brush_Panah')));
    await tester.pump();

    final slider = find.byKey(const Key('sketch_size_slider'));
    final sliderRect = tester.getRect(slider);
    await tester.dragFrom(
      sliderRect.center,
      Offset(0, -sliderRect.height * 0.35),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('ig_color_page_dot_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ig_color_1_2')));
    await tester.pump();
    await drawStroke(tester);

    final updatedBoard = tester.widget<SketchDrawingBoard>(
      find.byType(SketchDrawingBoard),
    );
    expect(updatedBoard.lines.length, 2);
    expect(updatedBoard.lines.last.brush, SketchBrush.arrow);
    expect(updatedBoard.lines.last.color, InstagramColorBar.colorPages[1][2]);
    expect(updatedBoard.lines.last.strokeWidth, greaterThan(10));
  });

  testWidgets('menggambar di area atas kanvas tetap terdeteksi dan tampil', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    final boardFinder = find.byType(SketchDrawingBoard);
    final rect = tester.getRect(boardFinder);

    // Seret di area atas antara badge "Bebek" dan tombol undo/eraser.
    await tester.dragFrom(
      Offset(rect.center.dx - 20, rect.top + 22),
      const Offset(40, 12),
    );
    await tester.pump();

    final board = tester.widget<SketchDrawingBoard>(boardFinder);
    expect(board.lines, hasLength(1));
    expect(board.lines.single.points.first.dy, lessThan(40));
  });

  testWidgets('panduan gambar tidak menabrak tombol undo/eraser atau slider', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    final boardRect = tester.getRect(find.byType(SketchDrawingBoard));
    final undoRect = tester.getRect(find.byKey(const Key('sketch_undo_button')));
    final sliderRect = tester.getRect(
      find.byKey(const Key('sketch_size_slider')),
    );

    // Cari ClipRect milik panduan di dalam SketchDrawingBoard
    final guideLayoutRect = tester.getRect(
      find
          .descendant(
            of: find.byType(SketchDrawingBoard),
            matching: find.byType(ClipRect),
          )
          .first,
    );

    expect(guideLayoutRect.top, greaterThanOrEqualTo(undoRect.bottom));
    expect(guideLayoutRect.left, greaterThanOrEqualTo(sliderRect.right));
    expect(guideLayoutRect.bottom, lessThan(boardRect.bottom));
  });

  testWidgets(
    'menampilkan header, hadiah EXP, instruksi, canvas, dan palet',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 917);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(harness());

      expect(find.text('Sketch\nChallenge'), findsOneWidget);
      expect(find.text('20 EXP'), findsOneWidget);
      expect(find.text('1/5'), findsOneWidget); // prompt pertama: Bebek
      expect(find.text('Bebek'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);

      final finish = tester.widget<FilledButton>(
        find.byKey(const Key('sketch_finish_button')),
      );
      expect(finish.onPressed, isNull);
    },
  );

  testWidgets('interaksi menggambar, undo, dan eraser bekerja', (tester) async {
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
    expect(find.byKey(const Key('sketch_clear_all_button')), findsOneWidget);

    await drawStroke(tester);
    await tester.pump();
    final board = tester.widget<SketchDrawingBoard>(
      find.byType(SketchDrawingBoard),
    );
    expect(board.lines, isEmpty);

    // Undo mengembalikan coretan yang dihapus eraser, lalu Hapus Semua bersihkan kanvas
    await tester.tap(find.byKey(const Key('sketch_undo_button')));
    await tester.pump();
    expect(
      tester.widget<SketchDrawingBoard>(find.byType(SketchDrawingBoard)).lines,
      isNotEmpty,
    );
    await tester.tap(find.byKey(const Key('sketch_clear_all_button')));
    await tester.pump();
    expect(
      tester.widget<SketchDrawingBoard>(find.byType(SketchDrawingBoard)).lines,
      isEmpty,
    );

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

  testWidgets('gambar anak dikirim untuk cover History', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;

    final repository = _FakeCompleteRepository(
      const SketchCompleteResult(
        starsEarned: 3,
        scoreAdded: 20,
        totalStars: 40,
        feedbackMessage: 'Bagus!',
        submissionId: 'hasil-1',
      ),
    );
    await tester.pumpWidget(harness(repository: repository));
    await drawStroke(tester);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('sketch_finish_button')));
      for (var i = 0; i < 50 && repository.uploads.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();

    expect(repository.uploads.single.$1, 'hasil-1');
    // Tanda tangan file PNG.
    expect(repository.uploads.single.$2.take(4), [0x89, 0x50, 0x4E, 0x47]);
  });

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

  testWidgets('tablet dan HP landscape memakai kanvas kiri + panel kanan', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(find.text('Sketch Challenge'), findsOneWidget);
    final board = tester.getRect(find.byType(SketchDrawingBoard));
    final finish = tester.getRect(
      find.byKey(const Key('sketch_finish_button')),
    );
    expect(finish.left, greaterThan(board.right));
    expect(tester.takeException(), isNull);

    await drawStroke(tester);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('sketch_finish_button')))
          .onPressed,
      isNotNull,
    );

    // HP diputar: layout landscape HP, kanvas tetap di kiri panel.
    tester.view.physicalSize = const Size(915, 412);
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(find.text('Sketch Challenge'), findsOneWidget);
    final boardPhone = tester.getRect(find.byType(SketchDrawingBoard));
    final finishPhone = tester.getRect(
      find.byKey(const Key('sketch_finish_button')),
    );
    expect(finishPhone.left, greaterThan(boardPhone.right));
    expect(tester.takeException(), isNull);
  });

  testWidgets('result screen memakai 2 kolom di tablet dan HP landscape', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    Widget resultApp() => MaterialApp(
      home: SketchChallengeResultScreen(
        prompt: const SketchChallengePrompt(
          id: 'bebek',
          title: 'Bebek',
          instruction: 'Gambar bebek',
          stepText: '1/5',
        ),
        lines: const [
          DrawnLine(
            color: Color(0xFF7C4DFF),
            strokeWidth: 5,
            points: [Offset(40, 40), Offset(140, 120)],
          ),
        ],
        canvasSize: const Size(300, 300),
        scoreAdded: 20,
        starsEarned: 3,
        feedbackMessage: 'Kupu-kupumu sudah jadi!',
      ),
    );

    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(resultApp());
    await tester.pumpAndSettle();

    final title = tester.getRect(find.text('Hebat!'));
    final card = tester.getRect(find.byType(ResultDrawingCard));
    expect(card.left, greaterThan(title.right));
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(915, 412);
    await tester.pumpWidget(resultApp());
    await tester.pumpAndSettle();

    final titlePhone = tester.getRect(find.text('Hebat!'));
    final cardPhone = tester.getRect(find.byType(ResultDrawingCard));
    expect(cardPhone.left, greaterThan(titlePhone.right));
    expect(tester.takeException(), isNull);
  });
}
