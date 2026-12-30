import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sketchoo/data/remote/remote_progress_repository.dart';

void main() {
  test('RemoteProgressRepository fetches and parses /progress/summary', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(
        request.url.toString(),
        'https://api.strkom.id/api/v1/progress/summary',
      );
      expect(request.headers['authorization'], 'Bearer token-abc');
      return http.Response(
        jsonEncode({
          'completed_activities_today': 2,
          'completed_missions': 3,
          'total_points': 255,
          'total_stars': 9,
          'sketches_completed': 4,
          'stories_created': 1,
        }),
        200,
      );
    });

    final repo = RemoteProgressRepository(
      baseUrl: 'https://api.strkom.id/api/v1',
      tokenProvider: () => 'token-abc',
      client: client,
    );

    final summary = await repo.fetchSummary();
    expect(summary.completedActivitiesToday, 2);
    expect(summary.completedMissions, 3);
    expect(summary.totalPoints, 255);
    expect(summary.totalStars, 9);
    expect(summary.remainingPointsForNextLevel, 45);
    expect(summary.sketchesCompleted, 4);
    expect(summary.storiesCreated, 1);
    expect(summary.totalDrawings, 5);
    expect(summary.level, 3);
  });
}
