import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/errors/app_failure.dart';
import '../../features/jelajah/repositories/explore_repository.dart';
import 'api_error.dart';

/// Menghubungkan Jelajah Cilik ke endpoint `/explore/*` di backend.
class RemoteExploreRepository implements ExploreRepository {
  RemoteExploreRepository({
    required this.baseUrl,
    required this.tokenProvider,
    this.onCorrectAnswer,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String? Function() tokenProvider;

  /// Dipanggil setelah jawaban benar tersimpan di server.
  final void Function()? onCorrectAnswer;
  final http.Client _client;

  String get _cleanBase => baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;

  Map<String, String> _headers(String token, {bool jsonBody = false}) => {
    HttpHeaders.acceptHeader: 'application/json',
    if (jsonBody) HttpHeaders.contentTypeHeader: 'application/json',
    HttpHeaders.authorizationHeader: 'Bearer $token',
  };

  String _requireToken() {
    final token = tokenProvider();
    if (token == null || token.isEmpty) {
      throw const AppFailure(
        message: 'Sesi kamu sudah berakhir. Silakan masuk lagi.',
        code: 'UNAUTHENTICATED',
      );
    }
    return token;
  }

  @override
  Future<List<ExploreActivity>> fetchActivities() async {
    final token = _requireToken();
    final response = await _send(
      () => _client
          .get(Uri.parse('$_cleanBase/explore/activities'), headers: _headers(token))
          .timeout(const Duration(seconds: 15)),
    );
    final decoded = jsonDecode(response.body);
    final items = decoded is Map<String, dynamic> ? decoded['items'] : null;
    if (items is! List) return const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(
          (row) => ExploreActivity(
            key: (row['key'] as String?) ?? '',
            title: (row['title'] as String?) ?? '',
            description: (row['description'] as String?) ?? '',
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<ExploreQuestion>> fetchQuestions({
    required String activityType,
    int limit = 25,
  }) async {
    final token = _requireToken();
    final uri = Uri.parse('$_cleanBase/explore/questions').replace(
      queryParameters: {
        'activity_type': activityType,
        'limit': '$limit',
      },
    );
    final response = await _send(
      () => _client
          .get(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 15)),
    );
    final decoded = jsonDecode(response.body);
    final items = decoded is Map<String, dynamic> ? decoded['items'] : null;
    if (items is! List) return const [];
    return items.whereType<Map<String, dynamic>>().map((row) {
      final rawOptions = row['options'] as List<dynamic>? ?? const [];
      final options = rawOptions
          .whereType<Map<String, dynamic>>()
          .map(
            (opt) => ExploreOption(
              key: (opt['key'] as String?) ?? '',
              label: (opt['label'] as String?) ?? '',
            ),
          )
          .toList(growable: false);
      return ExploreQuestion(
        id: (row['id'] as String?) ?? '',
        activityType: (row['activity_type'] as String?) ?? activityType,
        prompt: (row['prompt'] as String?) ?? '',
        options: options,
        imageUrl: row['image_url'] as String?,
        difficulty: row['difficulty'] as String?,
      );
    }).toList(growable: false);
  }

  @override
  Future<ExploreAttemptResult> submitAttempt({
    required String questionId,
    required String answer,
  }) async {
    final token = _requireToken();
    final response = await _send(
      () => _client
          .post(
            Uri.parse('$_cleanBase/explore/attempts'),
            headers: _headers(token, jsonBody: true),
            body: jsonEncode({
              'question_id': questionId,
              'answer': answer,
            }),
          )
          .timeout(const Duration(seconds: 15)),
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded['is_correct'] == true) onCorrectAnswer?.call();
    return ExploreAttemptResult(
      attemptId: (decoded['attempt_id'] as String?) ?? '',
      isCorrect: decoded['is_correct'] == true,
      feedback: (decoded['feedback'] as String?) ?? '',
      pointsAwarded: (decoded['points_awarded'] as num?)?.toInt() ?? 0,
      correctAnswerLabel: decoded['correct_answer_label'] as String?,
    );
  }

  @override
  Future<List<ExploreStageProgress>> fetchStageProgress() async {
    final token = tokenProvider();
    if (token == null || token.isEmpty) return const [];
    try {
      final response = await _client
          .get(
            Uri.parse('$_cleanBase/explore/stages'),
            headers: _headers(token),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 404 ||
          response.statusCode < 200 ||
          response.statusCode >= 300) {
        return const [];
      }
      final decoded = jsonDecode(response.body);
      final items = decoded is Map<String, dynamic> ? decoded['items'] : null;
      if (items is! List) return const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(
            (row) => ExploreStageProgress(
              questionId: (row['question_id'] as String?) ?? '',
              activityType: (row['activity_type'] as String?) ?? 'counting',
              prompt: (row['prompt'] as String?) ?? '',
              completedCount: (row['completed_count'] as num?)?.toInt() ?? 0,
            ),
          )
          .toList(growable: false);
    } on Object {
      return const [];
    }
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request();
    } on Object {
      throw const AppFailure(
        message: 'Tidak bisa menghubungi server. Periksa jaringan kamu.',
        isRetryable: true,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw appFailureFromResponse(response);
    }
    return response;
  }
}
