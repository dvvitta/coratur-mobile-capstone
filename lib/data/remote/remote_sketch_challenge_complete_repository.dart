import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../core/errors/app_failure.dart';
import '../../features/sketch_challenge/models/sketch_challenge_models.dart';
import '../../features/sketch_challenge/repositories/sketch_challenge_complete_repository.dart';
import 'api_error.dart';

class RemoteSketchChallengeCompleteRepository
    implements SketchChallengeCompleteRepository {
  RemoteSketchChallengeCompleteRepository({
    required this.baseUrl,
    required this.tokenProvider,
    this.onLevelCompleted,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String? Function() tokenProvider;

  /// Dipanggil setelah gambar yang mendapat bintang tersimpan di server.
  final void Function()? onLevelCompleted;
  final http.Client _client;

  @override
  Future<SketchCompleteResult> completeLevel({
    required String levelId,
    required int strokeCount,
    required int totalPoints,
    required int durationSeconds,
    required List<SketchTrace> strokes,
    String? artworkImageUrl,
  }) async {
    final token = tokenProvider();
    if (token == null || token.isEmpty) {
      throw const AppFailure(
        message: 'Sesi kamu sudah berakhir. Silakan masuk lagi.',
        code: 'UNAUTHENTICATED',
      );
    }

    final uri = Uri.parse(
      '${baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl}/sketch-challenge/complete',
    );

    final body = <String, dynamic>{
      'level_id': levelId,
      'stroke_count': strokeCount,
      'total_points': totalPoints,
      'duration_seconds': durationSeconds,
      'strokes': strokes.map((trace) => trace.points).toList(growable: false),
      // ignore: use_null_aware_elements
      if (artworkImageUrl != null) 'artwork_image_url': artworkImageUrl,
    };

    final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              HttpHeaders.contentTypeHeader: 'application/json',
              HttpHeaders.acceptHeader: 'application/json',
              HttpHeaders.authorizationHeader: 'Bearer $token',
            },
            body: jsonEncode(body),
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
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final starsEarned = (json['stars_earned'] as num?)?.toInt() ?? 0;
      if (starsEarned > 0) onLevelCompleted?.call();
      return SketchCompleteResult(
        starsEarned: starsEarned,
        scoreAdded: (json['score_added'] as num?)?.toInt() ?? 0,
        totalStars: (json['total_stars'] as num?)?.toInt() ?? 0,
        unlockedLevelId: json['unlocked_level_id'] as String?,
        feedbackMessage:
            json['feedback_message'] as String? ?? 'Gambar belum bisa dinilai.',
        submissionId: json['submission_id'] as String?,
      );
    } catch (_) {
      throw const AppFailure(
        message: 'Respons server tidak bisa dibaca. Coba lagi.',
        isRetryable: true,
      );
    }
  }

  @override
  Future<void> uploadArtwork({
    required String submissionId,
    required Uint8List pngBytes,
  }) async {
    final token = tokenProvider();
    if (token == null || token.isEmpty) return;
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse(
              '$base/sketch-challenge/submissions/$submissionId/artwork',
            ),
          )
          ..headers[HttpHeaders.authorizationHeader] = 'Bearer $token'
          ..files.add(
            http.MultipartFile.fromBytes(
              'image',
              pngBytes,
              filename: 'gambar.png',
              contentType: MediaType('image', 'png'),
            ),
          );
    final response = await http.Response.fromStream(
      await _client.send(request).timeout(const Duration(seconds: 30)),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw appFailureFromResponse(response);
    }
  }
}
