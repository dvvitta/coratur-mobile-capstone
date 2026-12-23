import 'dart:convert';
import 'dart:io';

import 'package:sketchoo/data/remote/remote_sketch_to_story_repository.dart';
import 'package:sketchoo/features/sketch_to_story/models/cerita_model.dart';
import 'package:sketchoo/features/sketch_to_story/services/gemini_story_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('RemoteSketchToStoryRepository', () {
    test('sends multipart image to backend /sketch-to-story/generate and parses response', () async {
      final tempDir = await Directory.systemTemp.createTemp('remote_story_ok');
      final imageFile = File('${tempDir.path}/sketch.png');
      await imageFile.writeAsBytes([137, 80, 78, 71, 1, 2, 3]);
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'https://api.strkom.id/api/v1/sketch-to-story/generate',
        );
        expect(request.headers['authorization'], 'Bearer jwt-token-123');

        return http.Response(
          jsonEncode({
            'story_id': '11111111-1111-1111-1111-111111111111',
            'judul': 'Ikan Emas di Laut Biru',
            'pesan_moral': 'Keberanian membawa teman baru.',
            'detected_object': 'ikan emas',
            'scenes': [
              {
                'teks': 'Ikan emas berenang lincah di terumbu karang.',
                'scene_theme': 'ocean',
                'motion_type': 'swim_wave',
                'sfx_type': 'splash',
              },
            ],
          }),
          200,
        );
      });

      final repo = RemoteSketchToStoryRepository(
        baseUrl: 'https://api.strkom.id/api/v1',
        tokenProvider: () => 'jwt-token-123',
        client: mockClient,
        fallbackService: GeminiStoryService(apiKeyOverride: ''),
      );

      final cerita = await repo.generateStory(imageFile);

      expect(cerita.judul, 'Ikan Emas di Laut Biru');
      expect(cerita.scenes, hasLength(1));
      expect(cerita.scenes.first.sceneTheme, StorySceneTheme.ocean);
      expect(cerita.scenes.first.motionType, StoryMotionType.swimWave);
      expect(cerita.scenes.first.sfxType, StorySfxType.splash);
    });

    test('falls back to mock story when token is missing or server errors', () async {
      final tempDir = await Directory.systemTemp.createTemp('remote_story_fb');
      final imageFile = File('${tempDir.path}/sketch.jpg');
      await imageFile.writeAsBytes([1, 2, 3, 4]);
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final repoNoToken = RemoteSketchToStoryRepository(
        baseUrl: 'https://api.strkom.id/api/v1',
        tokenProvider: () => null,
        fallbackService: GeminiStoryService(apiKeyOverride: ''),
      );

      final fallback = await repoNoToken.generateStory(imageFile);
      expect(fallback.judul, 'Mobil Merah yang Baik Hati');
    });
  });
}
