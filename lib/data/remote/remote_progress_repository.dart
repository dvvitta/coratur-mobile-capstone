import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/errors/app_failure.dart';
import '../../features/profile/models/progress_summary.dart';
import '../../features/profile/repositories/progress_repository.dart';
import 'api_error.dart';

/// Mengambil ringkasan progres belajar dari `GET /api/v1/progress/summary`.
class RemoteProgressRepository implements ProgressRepository {
  RemoteProgressRepository({
    required this.baseUrl,
    required this.tokenProvider,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String? Function() tokenProvider;
  final http.Client _client;

  @override
  Future<ProgressSummary> fetchSummary() async {
    final token = tokenProvider();
    if (token == null || token.isEmpty) {
      throw const AppFailure(
        message: 'Sesi kamu sudah berakhir. Silakan masuk lagi.',
        code: 'UNAUTHENTICATED',
      );
    }

    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final uri = Uri.parse('$cleanBase/progress/summary');

    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              HttpHeaders.acceptHeader: 'application/json',
              HttpHeaders.authorizationHeader: 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));
    } on Object {
      throw const AppFailure(
        message: 'Tidak bisa menghubungi server. Periksa jaringan kamu.',
        isRetryable: true,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw appFailureFromResponse(response);
    }

    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return ProgressSummary(
        completedActivitiesToday: _asInt(decoded['completed_activities_today']),
        completedMissions: _asInt(decoded['completed_missions']),
        totalPoints: _asInt(decoded['total_points']),
        totalStars: _asInt(decoded['total_stars']),
        sketchesCompleted: _asInt(decoded['sketches_completed']),
        storiesCreated: _asInt(decoded['stories_created']),
        unlockedBadgeCount: _asInt(decoded['badges_unlocked']),
      );
    } catch (_) {
      throw const AppFailure(
        message: 'Data progres tidak bisa dibaca. Coba lagi.',
        isRetryable: true,
      );
    }
  }

  static int _asInt(Object? value) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? 0;
}
