import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketchoo/features/history/screens/history_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sketchoo/data/remote/remote_history_repository.dart';
import 'package:sketchoo/data/remote/remote_sketch_challenge_complete_repository.dart';
import 'package:sketchoo/features/history/models/history_artwork_model.dart';
import 'package:sketchoo/features/history/repositories/history_repository.dart';
import 'package:sketchoo/features/history/widgets/history_artwork_card.dart';
import 'package:sketchoo/features/sketch_challenge/models/sketch_challenge_models.dart';
import 'package:sketchoo/features/sketch_challenge/services/sketch_canvas_exporter.dart';

class _RepeatedHistory implements HistoryRepository {
  final deleted = <String>[];
  bool offline = false;

  @override
  Future<void> deleteItem(HistoryArtwork artwork) async {
    if (offline) throw Exception('offline');
    deleted.add(artwork.id);
  }

  @override
  Future<void> deleteAll() async => deleted.add('semua');

  @override
  Future<List<HistoryArtwork>> fetchHistory() async => [
    for (final (index, title, stars) in [
      (0, 'Bebek', 2),
      (1, 'Bebek', 3),
      (2, 'Bebek', 3),
      (3, 'Kucing', 1),
    ])
      HistoryArtwork(
        id: '$index',
        title: title,
        levelLabel: 'Sketch Challenge',
        dateLabel: '-',
        imageAssetPath: 'assets/images/bintang.png',
        earnedStars: stars,
      ),
  ];
}

void main() {
  Future<List<HistoryArtwork>> fetch(List<Map<String, Object?>> items) =>
      RemoteHistoryRepository(
        baseUrl: 'http://x',
        tokenProvider: () => 't',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'items': items, 'next_cursor': null}),
            200,
          ),
        ),
      ).fetchHistory();

  Map<String, Object?> item(String type, String title, {int? score}) => {
    'id': '$type-$title',
    'type': type,
    'title': title,
    'score': score,
    'created_at': '2026-12-30T03:00:00Z',
  };

  test('cover bawaan sesuai permainan dan filenya ada', () async {
    final expected = {
      item('explore', 'Susun puzzle bebek', score: 5): 'puzzle/bebek.png',
      item('explore', 'Ada berapa bebek?', score: 5): 'hitung_hewan/bebek.png',
      item('explore', 'Pilih huruf A', score: 5): 'jelajah_kenali_huruf.png',
      item('explore', 'Permainan lain', score: 5): 'jelajah cilik.png',
      item('sketch_challenge', 'kupu_kupu', score: 20): 'kupu kupu.svg',
      item('story', 'Petualangan'): 'Friendly Elephant.png',
    };
    final artworks = await fetch(expected.keys.toList());
    expect(artworks, hasLength(expected.length));
    for (final (index, path) in expected.values.indexed) {
      expect(artworks[index].imageAssetPath, endsWith(path));
      expect(File(artworks[index].imageAssetPath).existsSync(), isTrue);
    }
  });

  test('bintang hanya untuk tantangan menggambar', () async {
    final artworks = await fetch([
      item('explore', 'Susun puzzle bebek', score: 20),
      item('story', 'Petualangan'),
      item('sketch_challenge', 'bebek', score: 15),
      {...item('sketch_challenge', 'ikan', score: 10), 'stars_earned': 3},
      item('sketch_challenge', 'kucing', score: 0),
    ]);
    expect(artworks.map((a) => a.earnedStars), [0, 0, 2, 3, 0]);
  });

  testWidgets('kartu tanpa bintang tidak menampilkan baris bintang', (
    tester,
  ) async {
    Future<void> pump(int stars) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 180,
            child: HistoryArtworkCard(
              artwork: HistoryArtwork(
                id: 'a',
                title: 'Karya',
                levelLabel: 'Jelajah Cilik',
                dateLabel: '1/1/2026',
                imageAssetPath: 'assets/puzzle/bebek.png',
                        earnedStars: stars,
              ),
            ),
          ),
        ),
      ),
    );
    await pump(0);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.byIcon(Icons.image_not_supported_rounded), findsNothing);
    await pump(2);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
  });

  testWidgets('cover hanya memuat bagian yang digambar', (tester) async {
    await tester.runAsync(() async {
      final png = await SketchCanvasExporter.exportCoverPng(const [
        DrawnLine(
          points: [Offset(500, 500), Offset(700, 600)],
          color: Colors.red,
        ),
      ]);
      final image = (await (await ui.instantiateImageCodec(
        png!,
      )).getNextFrame()).image;
      expect(image.width, closeTo(464, 2));
      expect(image.height, closeTo(264, 2));
      expect(await SketchCanvasExporter.exportCoverPng(const []), isNull);
    });
  });

  test('gambar dikirim ke hasil yang benar', () async {
    late http.Request sent;
    await RemoteSketchChallengeCompleteRepository(
      baseUrl: 'http://x/',
      tokenProvider: () => 't',
      client: MockClient((request) async {
        sent = request;
        return http.Response('{}', 201);
      }),
    ).uploadArtwork(submissionId: 'abc', pngBytes: utf8.encode('png'));
    expect(
      sent.url.toString(),
      'http://x/sketch-challenge/submissions/abc/artwork',
    );
    expect(sent.headers['authorization'], 'Bearer t');
    expect(sent.body, contains('image/png'));
  });

  testWidgets('mengulang gambar tidak menambah jumlah bintang', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HistoryScreen(repository: _RepeatedHistory())),
    );
    await tester.pumpAndSettle();
    expect(find.text('4 bintang'), findsOneWidget);
  });

  testWidgets('hapus satu karya, gagal saat offline, lalu hapus semua', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _RepeatedHistory()..offline = true;
    await tester.pumpWidget(
      MaterialApp(home: HistoryScreen(repository: repository)),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    // Tombol hapus tersembunyi sampai "Bersihkan" ditekan.
    expect(find.byKey(const Key('history_delete_3')), findsNothing);
    await tap('history_manage');
    await tap('history_delete_3');
    await tap('history_delete_confirm');
    expect(find.byKey(const Key('history_card_3')), findsOneWidget);

    repository.offline = false;
    await tap('history_delete_3');
    await tap('history_delete_confirm');
    expect(repository.deleted, ['3']);
    expect(find.byKey(const Key('history_card_3')), findsNothing);
    expect(find.byKey(const Key('history_card_0')), findsOneWidget);

    await tap('history_delete_all');
    await tap('history_delete_confirm');
    expect(repository.deleted, ['3', 'semua']);
    expect(find.text('Belum ada karya, nih!'), findsOneWidget);
    expect(find.byKey(const Key('history_manage')), findsNothing);
  });

  test('menghapus lewat server; jawaban salah tidak dianggap karya', () async {
    final requests = <String>[];
    final repository = RemoteHistoryRepository(
      baseUrl: 'http://x/',
      tokenProvider: () => 't',
      client: MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        return http.Response(
          '{"items":['
          '{"id":"1","type":"explore","title":"Benar","score":5},'
          '{"id":"2","type":"explore","title":"Salah","score":0}]}',
          200,
        );
      }),
    );
    final items = await repository.fetchHistory();
    expect(items.map((item) => item.title), ['Benar']);
    await repository.deleteItem(items.single);
    await repository.deleteAll();
    expect(requests.skip(1), ['DELETE /history/explore/1', 'DELETE /history']);
  });
}
