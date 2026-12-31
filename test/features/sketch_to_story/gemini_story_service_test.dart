import 'dart:convert';
import 'dart:io';

import 'package:sketchoo/features/sketch_to_story/models/cerita_model.dart';
import 'package:sketchoo/features/sketch_to_story/services/gemini_story_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('GeminiStoryService', () {
    test('parses valid Gemini structured JSON response into CeritaModel', () async {
      final tempDir = await Directory.systemTemp.createTemp('gemini_story_test');
      final imageFile = File('${tempDir.path}/sketch.png');
      await imageFile.writeAsBytes([137, 80, 78, 71, 1, 2, 3, 4]);

      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final mockClient = MockClient((request) async {
        expect(request.url.host, 'generativelanguage.googleapis.com');
        expect(request.url.queryParameters['key'], 'test-key');
        final body = jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {
                    'text': jsonEncode({
                      'judul': 'Kucing Biru di Taman',
                      'pesan_moral': 'Berbagi membuat hari semakin ceria.',
                      'scenes': [
                        {
                          'teks': 'Kucing biru melompat gembira di taman bunga.',
                          'scene_theme': 'forest',
                          'motion_type': 'walk_hop',
                          'sfx_type': 'birds',
                        },
                        {
                          'teks': 'Ia menari bersama kupu-kupu di bawah langit cerah.',
                          'scene_theme': 'sky',
                          'motion_type': 'celebrate_spin',
                          'sfx_type': 'sparkle',
                        },
                      ],
                    }),
                  },
                ],
              },
            },
          ],
        });
        return http.Response(body, 200);
      });

      final service = GeminiStoryService(
        client: mockClient,
        apiKeyOverride: 'test-key',
      );

      final cerita = await service.generateStory(imageFile);

      expect(cerita.judul, 'Kucing Biru di Taman');
      expect(cerita.pesanMoral, 'Berbagi membuat hari semakin ceria.');
      expect(cerita.scenes, hasLength(2));
      expect(cerita.scenes[0].sceneTheme, StorySceneTheme.forest);
      expect(cerita.scenes[0].motionType, StoryMotionType.walkHop);
      expect(cerita.scenes[0].sfxType, StorySfxType.birds);
      expect(cerita.scenes[1].sceneTheme, StorySceneTheme.sky);
      expect(cerita.scenes[1].motionType, StoryMotionType.celebrateSpin);
    });

    test('falls back to mock story when API returns error status', () async {
      final tempDir = await Directory.systemTemp.createTemp('gemini_story_err');
      final imageFile = File('${tempDir.path}/sketch.jpg');
      await imageFile.writeAsBytes([1, 2, 3, 4]);

      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final mockClient = MockClient(
        (_) async => http.Response('Internal Server Error', 500),
      );

      final service = GeminiStoryService(
        client: mockClient,
        apiKeyOverride: 'test-key',
      );

      final cerita = await service.generateStory(imageFile);

      expect(cerita.judul, 'Mobil Merah yang Baik Hati');
      expect(cerita.scenes, hasLength(2));
    });

    test('rotates to backup key when primary key returns 429', () async {
      final tempDir = await Directory.systemTemp.createTemp('gemini_rot_test');
      final imageFile = File('${tempDir.path}/sketch.png');
      await imageFile.writeAsBytes([137, 80, 78, 71, 1, 2, 3, 4]);

      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final usedKeys = <String>[];
      final mockClient = MockClient((request) async {
        final key = request.url.queryParameters['key'] ?? '';
        usedKeys.add(key);
        if (key == 'primary-key') {
          return http.Response('quota exceeded', 429);
        }
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'judul': 'Burung Biru',
                        'pesan_moral': 'Terbang tinggi.',
                        'scenes': [
                          {
                            'teks': 'Burung terbang di awan.',
                            'scene_theme': 'sky',
                            'motion_type': 'fly_float',
                            'sfx_type': 'birds',
                          },
                        ],
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final service = GeminiStoryService(
        client: mockClient,
        apiKeyOverride: 'primary-key, backup-key',
      );

      final cerita = await service.generateStory(imageFile);
      expect(cerita.judul, 'Burung Biru');
      expect(usedKeys, ['primary-key', 'backup-key']);
    });
  });
}
