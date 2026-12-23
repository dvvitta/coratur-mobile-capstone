import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/features/home/screens/home_screen.dart';
import 'package:sketchoo/features/home/widgets/home_adventure_card.dart';
import 'package:sketchoo/features/home/widgets/home_level_badge.dart';
import 'package:sketchoo/features/home/widgets/home_sketch_to_story_banner.dart';
import 'package:sketchoo/features/missions/models/mission_item.dart';
import 'package:sketchoo/features/missions/repositories/mission_repository.dart';
import 'package:sketchoo/features/missions/screens/missions_screen.dart';

void main() {
  Widget harness() {
    return MaterialApp(
      routes: {
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.missions: (_) => const MissionsScreen(),
        AppRoutes.history: (_) => const Scaffold(body: Text('History Screen')),
        AppRoutes.profile: (_) => const Scaffold(body: Text('Profile Screen')),
      },
      home: const HomeScreen(),
    );
  }

  testWidgets('menampilkan greeting user, petualangan, belajar, dan misi', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 1055);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());

    expect(find.byKey(const Key('home_portrait_layout')), findsOneWidget);
    expect(find.text('Halo, Arka!'), findsOneWidget);
    expect(find.byType(HomeAdventureCard), findsOneWidget);
    expect(find.text('Mau Belajar apa hari ini?'), findsOneWidget);
    expect(find.text('Sketch Challenge'), findsWidgets);
    expect(find.text('Jelajah Cilik'), findsOneWidget);
    expect(find.text('Sketch-to-Story'), findsWidgets);
    expect(find.text('Misi'), findsOneWidget);
    expect(find.text('Lihat semua'), findsOneWidget);
  });

  testWidgets('layout landscape memisahkan konten utama dan sidebar misi', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('home_tablet_landscape_layout')),
      findsOneWidget,
    );

    // Konten belajar tetap 2 kartu + banner Sketch-to-Story seperti portrait.
    expect(find.text('Sketch Challenge'), findsOneWidget);
    expect(find.text('Jelajah Cilik'), findsOneWidget);
    expect(find.byType(HomeSketchToStoryBanner), findsOneWidget);

    // Ringkasan level tampil di header landscape.
    expect(find.byType(HomeLevelBadge), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);

    // Sidebar misi berada di kanan, sejajar dengan banner petualangan.
    final bannerRect = tester.getRect(find.byType(HomeAdventureCard));
    final missionsRect = tester.getRect(
      find.byKey(const Key('home_see_all_missions')),
    );
    expect(missionsRect.left, greaterThan(bannerRect.right));
    expect(missionsRect.top, lessThan(bannerRect.bottom));
  });

  testWidgets('tiga mode layout: portrait HP, landscape HP, landscape tablet', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    // Portrait HP: layout portrait, tanpa ringkasan level.
    expect(find.byKey(const Key('home_portrait_layout')), findsOneWidget);
    expect(find.byType(HomeSketchToStoryBanner), findsOneWidget);
    expect(find.byType(HomeLevelBadge), findsNothing);

    // HP diputar: memakai layout khusus HP landscape, bukan portrait.
    tester.view.physicalSize = const Size(915, 412);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('home_phone_landscape_layout')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('home_portrait_layout')), findsNothing);
    expect(find.byType(HomeLevelBadge), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tablet landscape: memakai layout landscape tablet.
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('home_tablet_landscape_layout')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('home_phone_landscape_layout')), findsNothing);
    expect(find.text('Sketch Challenge'), findsOneWidget);
    expect(find.text('Jelajah Cilik'), findsOneWidget);
    expect(find.byType(HomeLevelBadge), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Kembali ke portrait ponsel.
    tester.view.physicalSize = const Size(412, 915);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_portrait_layout')), findsOneWidget);
    expect(find.byType(HomeSketchToStoryBanner), findsOneWidget);
    expect(find.byType(HomeLevelBadge), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HP landscape punya layout sendiri, tablet tidak overflow', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.devicePixelRatio = 1;

    // HP diputar memakai layout HP landscape yang terpisah.
    for (final size in [
      const Size(915, 412),
      const Size(844, 390),
      const Size(800, 360),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('home_phone_landscape_layout')),
        findsOneWidget,
        reason: '$size',
      );
      expect(
        find.byKey(const Key('home_tablet_landscape_layout')),
        findsNothing,
        reason: '$size',
      );

      final adventureRect = tester.getRect(find.byType(HomeAdventureCard));
      final sketchCardRect = tester.getRect(
        find.byKey(const Key('home_learning_sketch_challenge')),
      );
      final storyBannerRect = tester.getRect(
        find.byType(HomeSketchToStoryBanner),
      );
      expect(adventureRect.bottom, lessThanOrEqualTo(sketchCardRect.top));
      expect(storyBannerRect.top, greaterThanOrEqualTo(sketchCardRect.bottom));

      expect(tester.takeException(), isNull, reason: '$size');
    }

    // Tablet dan layar lebar memakai layout landscape tablet.
    for (final size in [
      const Size(1024, 768), // tablet landscape
      const Size(1280, 720), // smartboard / web
      const Size(1600, 900), // layar lebar
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('home_tablet_landscape_layout')),
        findsOneWidget,
        reason: '$size',
      );
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });

  testWidgets('klik Lihat semua membuka halaman Misi', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 1055);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());

    await tester.tap(find.byKey(const Key('home_see_all_missions')));
    await tester.pumpAndSettle();

    // Di halaman Misi
    expect(find.text('Misi'), findsOneWidget);
    expect(find.text('Kembali'), findsOneWidget);
    expect(find.text('1 dari 4 misi selesai'), findsOneWidget);
    expect(find.text('Selesaikan semua misi'), findsOneWidget);

    // Tombol kembali kembali ke Home
    await tester.tap(find.byKey(const Key('missions_back_button')));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Arka!'), findsOneWidget);
  });

  testWidgets('nav bar bawah membuka halaman History dan Profile', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 1055);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());

    // Navigasi ke History
    await tester.tap(find.byKey(const Key('nav_history_button')));
    await tester.pumpAndSettle();
    expect(find.text('History Screen'), findsOneWidget);

    // Kembali ke Home
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    // Navigasi ke Profile
    await tester.tap(find.byKey(const Key('nav_profile_button')));
    await tester.pumpAndSettle();
    expect(find.text('Profile Screen'), findsOneWidget);
  });

  testWidgets(
    'kartu misi beranda memakai ikon dan kategori dari data backend',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 1055);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(missionRepository: _ExploreMissionRepository()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Kenali benda di sekitarmu'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Misi "explore" harus tampil sebagai Jelajah Cilik, bukan Sketch
      // Challenge, dan ikonnya mengikuti data misi (permainan).
      expect(find.textContaining('Jelajah Cilik • '), findsOneWidget);
      expect(find.textContaining('Sketch Challenge • '), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/images/permainan.png',
        ),
        findsOneWidget,
      );
    },
  );
}

class _ExploreMissionRepository implements MissionRepository {
  @override
  Future<List<MissionItem>> fetchMissions() async {
    return const [
      MissionItem(
        id: 'explore-1',
        title: 'Kenali benda di sekitarmu',
        category: 'Jelajah Cilik',
        currentProgress: 0,
        totalProgress: 3,
        reward: 20,
        status: MissionStatus.notStarted,
        iconPath: 'assets/images/permainan.png',
      ),
    ];
  }
}
