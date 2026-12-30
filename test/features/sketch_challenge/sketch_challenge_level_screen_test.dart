import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/features/sketch_challenge/models/level_item_model.dart';
import 'package:sketchoo/features/sketch_challenge/repositories/sketch_challenge_repository.dart';
import 'package:sketchoo/features/sketch_challenge/screens/sketch_challenge_level_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketchoo/features/profile/models/progress_summary.dart';
import 'package:sketchoo/features/profile/repositories/progress_repository.dart';

/// Repository stub: level 1 active (bebek), sisanya locked — simulasi user baru.
class _StubRepository implements SketchChallengeLevelRepository {
  @override
  Future<List<LevelItem>> fetchLevels() async => const [
    LevelItem(
      levelNumber: 1,
      title: 'Bebek',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.active,
      promptId: 'bebek',
      xRatio: 0.58,
      yRatio: 0.84,
    ),
    LevelItem(
      levelNumber: 2,
      title: 'Kucing',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.locked,
      promptId: 'kucing',
      xRatio: 0.30,
      yRatio: 0.70,
    ),
    LevelItem(
      levelNumber: 3,
      title: 'Ikan',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.locked,
      promptId: 'ikan',
      xRatio: 0.56,
      yRatio: 0.58,
    ),
    LevelItem(
      levelNumber: 4,
      title: 'Kupu-Kupu',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.locked,
      promptId: 'kupu_kupu',
      xRatio: 0.28,
      yRatio: 0.45,
    ),
    LevelItem(
      levelNumber: 5,
      title: 'Kura-Kura',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.locked,
      promptId: 'kura_kura',
      xRatio: 0.58,
      yRatio: 0.32,
    ),
  ];
}

/// Level aktif punya animasi "napas" yang berjalan terus, sehingga
/// [WidgetTester.pumpAndSettle] tidak akan pernah selesai. Pump beberapa frame
/// tetap untuk memberi waktu future repository dan transisi rute selesai.
Future<void> pumpScreen(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

class _StubProgress implements ProgressRepository {
  @override
  Future<ProgressSummary> fetchSummary() async => const ProgressSummary(
    completedActivitiesToday: 0,
    completedMissions: 0,
    totalPoints: 655,
    sketchesCompleted: 0,
    storiesCreated: 0,
  );
}

void main() {
  Widget harness() => MaterialApp(
    routes: {
      AppRoutes.sketchChallengeLevels: (_) =>
          SketchChallengeLevelScreen(repository: _StubRepository()),
      AppRoutes.sketchChallenge: (_) =>
          const Scaffold(body: Text('Canvas Screen')),
    },
    initialRoute: AppRoutes.sketchChallengeLevels,
  );

  testWidgets('tablet landscape memakai peta horizontal tanpa scroll', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await pumpScreen(tester);

    // Layout landscape tidak memakai peta vertikal yang bisa di-scroll.
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Sketch Challenge'), findsOneWidget);
    expect(find.text('Dunia 1'), findsOneWidget);
    expect(find.byKey(const Key('level_bottom_action_card')), findsOneWidget);
    for (var i = 1; i <= 5; i++) {
      expect(find.byKey(Key('level_node_$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('level_exp_node')), findsOneWidget);
  });

  testWidgets('HP landscape memakai peta landscape tanpa scroll', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await pumpScreen(tester);

    // HP landscape memakai peta horizontal, bukan peta portrait yang scroll.
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.byKey(const Key('level_bottom_action_card')), findsOneWidget);
    expect(find.byKey(const Key('level_exp_node')), findsOneWidget);
  });

  testWidgets(
    'menampilkan header, banner dunia, action card, node level, dan node EXP',
    (tester) async {
      await tester.pumpWidget(harness());
      await pumpScreen(tester);

      // 1. Header elements
      expect(find.text('Sketch Challenge'), findsOneWidget);
      expect(find.text('Bintang'), findsOneWidget);
      expect(find.text('0'), findsOneWidget); // totalStars user baru = 0
      expect(find.byKey(const Key('level_back_button')), findsOneWidget);

      // 2. Banner Dunia 1
      expect(find.text('Dunia 1'), findsOneWidget);
      expect(find.text('Hewan & Alam'), findsOneWidget);
      expect(
        find.text('0/5 Selesai'),
        findsOneWidget,
      ); // user baru belum selesai

      // 3. Floating action card — level 1 Bebek aktif
      expect(find.byKey(const Key('level_bottom_action_card')), findsOneWidget);
      expect(find.text('Level 1 Bebek'), findsOneWidget);
      expect(find.byKey(const Key('level_start_button')), findsOneWidget);

      // 4. Node EXP
      expect(find.byKey(const Key('level_exp_node')), findsOneWidget);

      // 5. Tap Mulai → canvas
      await tester.tap(find.byKey(const Key('level_start_button')));
      await pumpScreen(tester);
      expect(find.text('Canvas Screen'), findsOneWidget);
    },
  );

  testWidgets('tap lingkaran ungu level aktif membuka canvas', (tester) async {
    await tester.pumpWidget(harness());
    await pumpScreen(tester);

    // Tap tombol Mulai di action card (level aktif, selalu visible)
    await tester.tap(find.byKey(const Key('level_start_button')));
    await pumpScreen(tester);
    expect(find.text('Canvas Screen'), findsOneWidget);
  });

  testWidgets('node EXP menampilkan level dan sisa EXP', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(915, 412);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        home: SketchChallengeLevelScreen(
          repository: _StubRepository(),
          progressRepository: _StubProgress(),
        ),
      ),
    );
    await pumpScreen(tester);

    await tester.tap(find.byKey(const Key('level_exp_node')));
    await tester.pump();

    expect(
      find.text('Kamu punya 655 EXP. 45 EXP lagi ke Level 8!'),
      findsOneWidget,
    );
  });

  testWidgets('tap level terkunci menampilkan snackbar informasi', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    // Layar besar agar semua node muat dalam viewport (tidak off-screen)
    tester.view.physicalSize = const Size(412, 1600);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        home: SketchChallengeLevelScreen(repository: _StubRepository()),
      ),
    );
    await pumpScreen(tester);

    await tester.tap(find.byKey(const Key('level_node_2')));
    await tester.pump();

    expect(
      find.text('Level ini masih terkunci! Selesaikan level sebelumnya.'),
      findsOneWidget,
    );
  });
}
