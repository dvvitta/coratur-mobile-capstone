import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sketchoo/features/jelajah/models/jelajah_stage_models.dart';
import 'package:sketchoo/features/jelajah/models/susun_gambar_level.dart';
import 'package:sketchoo/features/jelajah/repositories/explore_repository.dart';
import 'package:sketchoo/features/jelajah/screens/jelajah_stage_level_screen.dart';
import 'package:sketchoo/features/jelajah/screens/susun_gambar_screen.dart';
import 'package:sketchoo/features/jelajah/services/jelajah_progress_service.dart';

class _FakeExploreRepository implements ExploreRepository {
  _FakeExploreRepository({this.questions = const [], this.progress = const []});

  final List<ExploreQuestion> questions;
  final List<ExploreStageProgress> progress;
  final requestedTypes = <String>[];
  final attempts = <(String, String)>[];

  @override
  Future<List<ExploreActivity>> fetchActivities() async => const [];

  @override
  Future<List<ExploreQuestion>> fetchQuestions({
    required String activityType,
    int limit = 25,
  }) async {
    requestedTypes.add(activityType);
    return questions;
  }

  @override
  Future<ExploreAttemptResult> submitAttempt({
    required String questionId,
    required String answer,
  }) async {
    attempts.add((questionId, answer));
    return const ExploreAttemptResult(
      attemptId: 'x',
      isCorrect: true,
      feedback: '',
      pointsAwarded: 5,
    );
  }

  @override
  Future<List<ExploreStageProgress>> fetchStageProgress() async => progress;
}

ExploreQuestion _question(String id, String prompt) => ExploreQuestion(
  id: id,
  activityType: 'puzzle',
  prompt: prompt,
  options: const [],
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Finder pieceFinder(int piece) =>
      find.byKey(ValueKey('susun_gambar_piece_$piece'));

  Offset cellCenter(WidgetTester tester, SusunGambarLevel level, int cell) {
    final board = tester.getRect(find.byKey(const Key('susun_gambar_board')));
    return board.topLeft +
        Offset(
          (cell % level.columns + 0.5) * board.width / level.columns,
          (cell ~/ level.columns + 0.5) * board.height / level.rows,
        );
  }

  Future<void> dragTo(WidgetTester tester, int piece, Offset target) async {
    final from = tester.getCenter(pieceFinder(piece));
    await tester.timedDragFrom(
      from,
      target - from,
      const Duration(milliseconds: 200),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> solve(WidgetTester tester, SusunGambarLevel level) async {
    for (var i = 0; i < level.pieceCount; i++) {
      await dragTo(tester, i, cellCenter(tester, level, i));
    }
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
  }

  test('level dan stage puzzle memakai id dan urutan yang sama', () {
    expect(
      susunGambarLevels.map((l) => l.id),
      susunGambarStages.map((s) => s.stageId),
    );
  });

  testWidgets('kepingan salah kembali, kepingan benar menempel', (
    tester,
  ) async {
    setSize(tester, const Size(412, 915));
    await tester.pumpWidget(const MaterialApp(home: SusunGambarScreen()));
    await tester.pumpAndSettle();
    final level = susunGambarLevels.first;
    final home = tester.getRect(pieceFinder(0));

    await dragTo(tester, 0, cellCenter(tester, level, 3));
    await tester.pumpAndSettle();
    expect(tester.getRect(pieceFinder(0)), home);
    expect(find.text('Coba di tempat lain, ya!'), findsOneWidget);

    await dragTo(
      tester,
      0,
      cellCenter(tester, level, 0) + const Offset(25, 20),
    );
    await tester.pumpAndSettle();
    expect(
      (tester.getCenter(pieceFinder(0)) - cellCenter(tester, level, 0))
          .distance,
      lessThan(1),
    );
  });

  testWidgets('menyelesaikan puzzle mengirim soal yang cocok lalu lanjut', (
    tester,
  ) async {
    setSize(tester, const Size(412, 915));
    final repo = _FakeExploreRepository(
      questions: [
        _question('q-panda', 'Susun puzzle panda'),
        _question('q-bebek', 'Susun puzzle bebek'),
      ],
    );
    final completed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: SusunGambarScreen(
          exploreRepository: repo,
          onStageCompleted: completed.add,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await solve(tester, susunGambarLevels.first);

    expect(completed, ['bebek']);
    expect(repo.requestedTypes, ['puzzle']);
    expect(repo.attempts, [('q-bebek', 'selesai')]);

    await tester.tap(find.byKey(const Key('hitung_hewan_result_action_button')));
    await tester.pumpAndSettle();
    expect(find.text('Yuk, susun gambar panda!'), findsOneWidget);
  });

  testWidgets('tanpa soal yang cocok tidak ada poin salah stage', (
    tester,
  ) async {
    setSize(tester, const Size(412, 915));
    final repo = _FakeExploreRepository(
      questions: [_question('q-panda', 'Susun puzzle panda')],
    );
    await tester.pumpWidget(
      MaterialApp(home: SusunGambarScreen(exploreRepository: repo)),
    );
    await tester.pumpAndSettle();
    await solve(tester, susunGambarLevels.first);
    expect(repo.attempts, isEmpty);
  });

  testWidgets('semua level muat dan bisa diselesaikan di tiap ukuran layar', (
    tester,
  ) async {
    for (final size in const [
      Size(360, 640),
      Size(412, 915),
      Size(844, 390),
      Size(1024, 768),
      Size(768, 1024),
    ]) {
      setSize(tester, size);
      for (var i = 0; i < susunGambarLevels.length; i++) {
        final level = susunGambarLevels[i];
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: SusunGambarScreen(initialLevelIndex: i),
          ),
        );
        await tester.pumpAndSettle();
        final tray = tester.getRect(find.byKey(const Key('susun_gambar_tray')));
        for (var p = 0; p < level.pieceCount; p++) {
          final rect = tester.getRect(pieceFinder(p));
          expect(tray.contains(rect.topLeft), isTrue, reason: '$size $i $p');
          expect(tray.contains(rect.bottomRight), isTrue);
          // Tetap cukup besar untuk jari anak.
          expect(rect.shortestSide, greaterThanOrEqualTo(44));
        }
        await solve(tester, level);
        expect(
          find.byKey(const Key('hitung_hewan_result_popup')),
          findsOneWidget,
          reason: '$size $i',
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('peta stage mencatat puzzle dan membuka stage berikutnya', (
    tester,
  ) async {
    setSize(tester, const Size(412, 915));
    await tester.pumpWidget(
      MaterialApp(
        home: JelajahStageLevelScreen(
          feature: JelajahFeatureKind.susunGambar,
          progressService: JelajahProgressService(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('jelajah_stage_start_button')));
    await tester.pumpAndSettle();
    await solve(tester, susunGambarLevels.first);
    await tester.tap(find.byKey(const Key('hitung_hewan_result_action_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('susun_gambar_back_button')));
    await tester.pumpAndSettle();
    expect(find.text('1/4 Selesai'), findsOneWidget);
    expect(find.text('Stage 2 • Puzzle Panda'), findsOneWidget);
  });

  test('progres puzzle dari backend tidak tercampur Hitung Hewan', () async {
    final service = JelajahProgressService(
      exploreRepository: _FakeExploreRepository(
        progress: const [
          ExploreStageProgress(
            questionId: 'q',
            activityType: 'puzzle',
            prompt: 'Susun puzzle bebek',
            completedCount: 2,
          ),
        ],
      ),
    );
    expect(await service.loadCounts(), {'susun_gambar:bebek': 2});
  });
}
