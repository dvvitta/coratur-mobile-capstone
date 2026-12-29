import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/core/errors/app_failure.dart';
import 'package:sketchoo/data/remote/remote_badge_repository.dart';
import 'package:sketchoo/data/remote/remote_explore_repository.dart';
import 'package:sketchoo/features/badges/controllers/badge_celebration_controller.dart';
import 'package:sketchoo/features/badges/models/badge_catalog.dart';
import 'package:sketchoo/features/badges/models/badge_item.dart';
import 'package:sketchoo/features/badges/repositories/badge_repository.dart';
import 'package:sketchoo/features/badges/screens/badge_collection_screen.dart';
import 'package:sketchoo/features/badges/widgets/badge_celebration_host.dart';
import 'package:sketchoo/features/missions/models/mission_item.dart';
import 'package:sketchoo/features/profile/screens/profile_screen.dart';

class _FakeBadgeRepository implements BadgeRepository {
  List<String> newIds = [];
  bool failFetch = false;

  @override
  Future<List<BadgeItem>> fetchBadges() async {
    if (failFetch) throw const AppFailure(message: 'Server sedang istirahat.');
    return [for (final b in badgeCatalog) b.toItem(owned: false, progress: 0.5)];
  }

  @override
  Future<List<BadgeItem>> takeNewBadges() async {
    final ids = newIds;
    newIds = [];
    return [
      for (final b in badgeCatalog)
        if (ids.contains(b.id)) b.toItem(owned: true),
    ];
  }
}

void main() {
  late _FakeBadgeRepository repository;
  late BadgeCelebrationController controller;
  String? userId;

  setUp(() {
    userId = 'anak-1';
    repository = _FakeBadgeRepository();
    controller = BadgeCelebrationController(
      repository: repository,
      userIdProvider: () => userId,
    );
  });

  Widget app() => MaterialApp(
    navigatorKey: controller.navigatorKey,
    routes: {
      '/': (_) => const Scaffold(body: Text('Halaman permainan')),
      AppRoutes.badges: (_) => BadgeCollectionScreen(repository: repository),
    },
    builder: (_, child) =>
        BadgeCelebrationHost(controller: controller, child: child!),
  );

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> check(WidgetTester tester) async {
    controller.scheduleCheck();
    await tester.pump(controller.delay);
    await tester.pumpAndSettle();
  }

  testWidgets('beberapa badge dirayakan bergantian lalu selesai', (
    tester,
  ) async {
    setSize(tester, const Size(844, 390));
    repository.newIds = ['pelukis_hebat', 'jago_puzzle'];
    await tester.pumpWidget(app());
    await check(tester);
    expect(find.text('Pelukis Hebat'), findsOneWidget);
    await tester.tap(find.byKey(const Key('badge_celebration_dismiss')));
    await tester.pumpAndSettle();
    expect(find.text('Jago Puzzle'), findsOneWidget);
    await tester.tap(find.byKey(const Key('badge_celebration_dismiss')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('badge_celebration')), findsNothing);

    await check(tester);
    expect(find.byKey(const Key('badge_celebration')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tombol koleksi membuka halaman badge', (tester) async {
    setSize(tester, const Size(412, 915));
    repository.newIds = ['jago_puzzle'];
    await tester.pumpWidget(app());
    await check(tester);
    await tester.tap(find.byKey(const Key('badge_celebration_open')));
    await tester.pumpAndSettle();
    expect(find.text('Koleksi Badge'), findsOneWidget);
    expect(find.byKey(const Key('badge_celebration')), findsNothing);
  });

  testWidgets('popup tidak muncul setelah keluar akun', (tester) async {
    repository.newIds = ['jago_puzzle'];
    await tester.pumpWidget(app());
    userId = null;
    await check(tester);
    expect(find.byKey(const Key('badge_celebration')), findsNothing);
  });

  MissionItem mission(int progress) => MissionItem(
    id: 'm1',
    title: 'Susun 2 puzzle',
    category: 'Susun Gambar',
    currentProgress: progress,
    totalProgress: 2,
    reward: 20,
    status: progress == 2 ? MissionStatus.completed : MissionStatus.inProgress,
    iconPath: 'assets/images/permainan.png',
  );

  testWidgets('misi yang baru selesai dirayakan satu kali', (tester) async {
    setSize(tester, const Size(844, 390));
    await tester.pumpWidget(app());
    controller.observeMissions([mission(1)]);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mission_celebration')), findsNothing);

    controller.observeMissions([mission(2)]);
    controller.observeMissions([mission(2)]);
    await tester.pumpAndSettle();
    expect(find.text('Susun 2 puzzle'), findsOneWidget);
    expect(find.byKey(const Key('badge_celebration_open')), findsNothing);
    await tester.tap(find.byKey(const Key('badge_celebration_dismiss')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mission_celebration')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('misi yang sudah selesai atau milik akun lain tidak dirayakan', () {
    controller.observeMissions([mission(2)]);
    expect(controller.current, isNull);
    controller.observeMissions([mission(1)]);
    userId = 'anak-2';
    controller.observeMissions([mission(2)]);
    expect(controller.current, isNull);
  });

  testWidgets('koleksi menampilkan error dan bisa dicoba lagi', (tester) async {
    setSize(tester, const Size(412, 915));
    repository.failFetch = true;
    await tester.pumpWidget(
      MaterialApp(home: BadgeCollectionScreen(repository: repository)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Server sedang istirahat.'), findsOneWidget);
    repository.failFetch = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Pelukis Hebat'), findsOneWidget);
  });

  testWidgets('Profil membuka koleksi dari repository, bukan data contoh', (
    tester,
  ) async {
    setSize(tester, const Size(412, 915));
    await tester.pumpWidget(
      MaterialApp(home: ProfileScreen(badgeRepository: repository)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_stat_badges')));
    await tester.pumpAndSettle();
    final screen = tester.widget<BadgeCollectionScreen>(
      find.byType(BadgeCollectionScreen),
    );
    expect(screen.repository, same(repository));
  });

  test('RemoteBadgeRepository membaca status, tanggal, dan badge baru', () async {
    final remote = RemoteBadgeRepository(
      baseUrl: 'https://contoh.test/api/v1/',
      tokenProvider: () => 'token',
      client: MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer token');
        if (request.method == 'POST') {
          expect(request.url.path, '/api/v1/badges/check');
          return http.Response(
            jsonEncode({
              'new_badges': ['jago_puzzle', 'badge_masa_depan'],
            }),
            201,
          );
        }
        expect(request.url.path, '/api/v1/badges');
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'pelukis_hebat',
                'current': 1,
                'target': 1,
                'owned': true,
                'obtained_at': '2026-12-29T05:00:00Z',
              },
              {
                'id': 'kreatif_banget',
                'current': 1,
                'target': 4,
                'owned': false,
                'obtained_at': null,
              },
            ],
          }),
          200,
        );
      }),
    );
    final badges = {for (final b in await remote.fetchBadges()) b.id: b};
    expect(badges, hasLength(badgeCatalog.length));
    expect(badges['pelukis_hebat']!.status, BadgeStatus.owned);
    expect(badges['pelukis_hebat']!.obtainedDate, endsWith('Des 2026'));
    expect(badges['kreatif_banget']!.progress, 0.25);
    expect(badges['jago_puzzle']!.status, BadgeStatus.locked);
    expect((await remote.takeNewBadges()).map((b) => b.id), ['jago_puzzle']);
  });

  test('hanya jawaban benar yang memicu pengecekan badge', () async {
    var calls = 0;
    var correct = false;
    final explore = RemoteExploreRepository(
      baseUrl: 'https://contoh.test',
      tokenProvider: () => 'token',
      onCorrectAnswer: () => calls++,
      client: MockClient(
        (_) async => http.Response(jsonEncode({'is_correct': correct}), 201),
      ),
    );
    await explore.submitAttempt(questionId: 'q', answer: 'x');
    expect(calls, 0);
    correct = true;
    await explore.submitAttempt(questionId: 'q', answer: 'x');
    expect(calls, 1);
  });
}
