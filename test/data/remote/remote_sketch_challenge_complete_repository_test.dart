import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:sketchoo/data/remote/remote_sketch_challenge_complete_repository.dart';
import 'package:sketchoo/features/sketch_challenge/models/sketch_challenge_models.dart';

void main() {
  const baseUrl = 'https://example.test/api/v1';

  test(
    'mengirim strokes ternormalisasi dan memetakan hasil 0 bintang',
    () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'stars_earned': 0,
            'score_added': 0,
            'total_stars': 30,
            'unlocked_level_id': null,
            'feedback_message':
                'Gambarnya belum mengikuti garis putus-putus. Coba lagi ya!',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = RemoteSketchChallengeCompleteRepository(
        baseUrl: baseUrl,
        tokenProvider: () => 'token-123',
        client: client,
      );

      final result = await repository.completeLevel(
        levelId: 'bebek',
        strokeCount: 2,
        totalPoints: 12,
        durationSeconds: 4,
        strokes: const [
          SketchTrace([
            [0.1, 0.2],
            [0.3, 0.4],
          ]),
        ],
      );

      expect(captured.method, 'POST');
      expect(captured.url.toString(), '$baseUrl/sketch-challenge/complete');
      expect(captured.headers['authorization'], 'Bearer token-123');

      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['level_id'], 'bebek');
      expect(body['strokes'], [
        [
          [0.1, 0.2],
          [0.3, 0.4],
        ],
      ]);

      expect(result.starsEarned, 0);
      expect(result.scoreAdded, 0);
      expect(result.totalStars, 30);
      expect(result.feedbackMessage, contains('belum mengikuti garis'));
    },
  );

  test('respons tanpa stars_earned tidak dianggap 1 bintang', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'feedback_message': 'Belum bisa dinilai.'}),
        200,
        headers: {'content-type': 'application/json'},
      ),
    );

    final repository = RemoteSketchChallengeCompleteRepository(
      baseUrl: baseUrl,
      tokenProvider: () => 'token-123',
      client: client,
    );

    final result = await repository.completeLevel(
      levelId: 'bebek',
      strokeCount: 0,
      totalPoints: 0,
      durationSeconds: 0,
      strokes: const [],
    );

    expect(result.starsEarned, 0);
    expect(result.scoreAdded, 0);
  });
}
