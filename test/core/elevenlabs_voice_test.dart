import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sketchoo/core/services/elevenlabs_voice.dart';

void main() {
  late Directory cache;
  late List<Map<String, dynamic>> requests;

  setUp(() {
    cache = Directory.systemTemp.createTempSync('voice_test');
    requests = [];
  });
  tearDown(() => cache.deleteSync(recursive: true));

  ElevenLabsVoice voice(
    int Function(String model) status, {
    String? key = 'key',
  }) => ElevenLabsVoice(
    readEnv: (name) => name == 'ELEVENLABS_API_KEY' ? key : 'voice',
    cacheDirectory: cache,
    client: MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      requests.add(body);
      return http.Response.bytes([1, 2, 3], status(body['model_id'] as String));
    }),
  );

  test(
    'dikunci ke bahasa Indonesia dan kalimat sama hanya dibuat sekali',
    () async {
      final service = voice((_) => 200)..prefetch('Halo Kiko');
      final source = await service.load('Halo Kiko');
      await voice((_) => 200).load(' Halo Kiko ');

      expect(requests, hasLength(1));
      expect(requests.single['model_id'], 'eleven_v4');
      expect(requests.single['language_code'], 'id');
      expect(File((source! as DeviceFileSource).path).readAsBytesSync(), [
        1,
        2,
        3,
      ]);

      await service.load('Halo Miko');
      expect(requests, hasLength(2));
    },
  );

  test('model kedua dipakai kalau model pertama ditolak', () async {
    final source = await voice((m) => m == 'eleven_v4' ? 400 : 200).load('Hai');
    expect(source, isNotNull);
    expect(requests.map((r) => r['model_id']), ElevenLabsVoice.models);
  });

  test(
    'kuota habis: langsung gagal, tidak disimpan, bisa dicoba lagi',
    () async {
      var status = 401;
      final service = voice((_) => status);
      expect(await service.load('Hai'), isNull);
      expect(requests, hasLength(1));
      status = 200;
      expect(await service.load('Hai'), isNotNull);
    },
  );

  test('tanpa API key tidak ada permintaan', () async {
    expect(await voice((_) => 200, key: null).load('Hai'), isNull);
    expect(requests, isEmpty);
  });

  test('rotasi ke key cadangan saat key utama kena limit 429', () async {
    final usedKeys = <String>[];
    final service = ElevenLabsVoice(
      readEnv: (name) =>
          name == 'ELEVENLABS_API_KEY' ? 'el-1, el-2' : 'voice',
      cacheDirectory: cache,
      client: MockClient((request) async {
        final key = request.headers['xi-api-key'] ?? '';
        usedKeys.add(key);
        if (key == 'el-1') return http.Response('quota', 429);
        return http.Response.bytes([4, 5, 6], 200);
      }),
    );

    final first = await service.load('Halo satu');
    expect(first, isNotNull);
    expect(usedKeys, ['el-1', 'el-2']);

    final second = await service.load('Halo dua');
    expect(second, isNotNull);
    expect(usedKeys, ['el-1', 'el-2', 'el-2']);
  });
}
