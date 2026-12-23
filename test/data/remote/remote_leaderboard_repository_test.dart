import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sketchoo/data/remote/remote_leaderboard_repository.dart';
import 'package:sketchoo/features/authentication/models/auth_user.dart';
import 'package:sketchoo/features/profile/models/progress_summary.dart';
import 'package:sketchoo/features/profile/repositories/progress_repository.dart';

class _FakeProgressRepository implements ProgressRepository {
  @override
  Future<ProgressSummary> fetchSummary() async => const ProgressSummary(
    completedActivitiesToday: 1,
    completedMissions: 1,
    totalPoints: 35,
    sketchesCompleted: 1,
    storiesCreated: 0,
  );
}

void main() {
  test('RemoteLeaderboardRepository parses /leaderboard when available', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/leaderboard');
      return http.Response(
        jsonEncode({
          'items': [
            {
              'rank': 1,
              'user_id': 'u2',
              'name': 'Dina',
              'score': 90,
              'is_current_user': false,
            },
            {
              'rank': 2,
              'user_id': 'u1',
              'name': 'Budi',
              'score': 35,
              'is_current_user': true,
            },
          ],
        }),
        200,
      );
    });

    final repo = RemoteLeaderboardRepository(
      progressRepository: _FakeProgressRepository(),
      userProvider: () => const AuthUser(id: 'u1', name: 'Budi', email: 'b@t.id'),
      profilePhotoProvider: () => null,
      baseUrl: 'https://api.strkom.id/api/v1',
      tokenProvider: () => 'tok',
      client: client,
    );

    final items = await repo.fetchGlobal();
    expect(items, hasLength(2));
    expect(items.first.name, 'Dina');
    expect(items.last.isCurrentUser, isTrue);
  });

  test('RemoteLeaderboardRepository falls back to /progress/summary when /leaderboard returns 404', () async {
    final client = MockClient((_) async => http.Response('Not Found', 404));

    final repo = RemoteLeaderboardRepository(
      progressRepository: _FakeProgressRepository(),
      userProvider: () => const AuthUser(id: 'u1', name: 'Budi', email: 'b@t.id'),
      profilePhotoProvider: () => null,
      baseUrl: 'https://api.strkom.id/api/v1',
      tokenProvider: () => 'tok',
      client: client,
    );

    final items = await repo.fetchGlobal();
    expect(items, hasLength(1));
    expect(items.first.name, 'Budi');
    expect(items.first.score, 35);
    expect(items.first.isCurrentUser, isTrue);
  });
}
