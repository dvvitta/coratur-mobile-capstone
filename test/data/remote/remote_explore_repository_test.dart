import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sketchoo/data/remote/remote_explore_repository.dart';

void main() {
  const baseUrl = 'https://api.strkom.id/api/v1';

  test('RemoteExploreRepository fetches activities, questions, and submits attempts', () async {
    final client = MockClient((request) async {
      expect(request.headers['authorization'], 'Bearer token-xyz');

      if (request.url.path.endsWith('/explore/activities')) {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'key': 'counting',
                'title': 'Berhitung',
                'description': 'Hitung benda',
              },
            ],
          }),
          200,
        );
      }

      if (request.url.path.endsWith('/explore/questions')) {
        expect(request.url.queryParameters['activity_type'], 'counting');
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'q-1',
                'activity_type': 'counting',
                'prompt': 'Ada berapa bebek?',
                'options': [
                  {'key': '5', 'label': '5'},
                ],
              },
            ],
          }),
          200,
        );
      }

      if (request.url.path.endsWith('/explore/attempts')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['question_id'], 'q-1');
        expect(body['answer'], '5');
        return http.Response(
          jsonEncode({
            'attempt_id': 'a-1',
            'is_correct': true,
            'feedback': 'Hebat!',
            'points_awarded': 5,
            'correct_answer_label': '5',
          }),
          201,
        );
      }

      return http.Response('Not found', 404);
    });

    final repo = RemoteExploreRepository(
      baseUrl: baseUrl,
      tokenProvider: () => 'token-xyz',
      client: client,
    );

    final activities = await repo.fetchActivities();
    expect(activities, hasLength(1));
    expect(activities.first.key, 'counting');

    final questions = await repo.fetchQuestions(activityType: 'counting');
    expect(questions, hasLength(1));
    expect(questions.first.id, 'q-1');

    final attempt = await repo.submitAttempt(questionId: 'q-1', answer: '5');
    expect(attempt.isCorrect, isTrue);
    expect(attempt.pointsAwarded, 5);
  });
}
