import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/errors/app_failure.dart';
import '../../features/history/models/history_artwork_model.dart';
import '../../features/history/repositories/history_repository.dart';
import '../../features/history/services/history_cover.dart';
import 'api_error.dart';

class RemoteHistoryRepository implements HistoryRepository {
  RemoteHistoryRepository({
    required this.baseUrl,
    required this.tokenProvider,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String? Function() tokenProvider;
  final http.Client _client;

  @override
  Future<List<HistoryArtwork>> fetchHistory() async {
    final token = tokenProvider();
    if (token == null || token.isEmpty) {
      throw const AppFailure(
        message: 'Sesi kamu sudah berakhir. Silakan masuk lagi.',
        code: 'UNAUTHENTICATED',
      );
    }
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    try {
      final results = <HistoryArtwork>[];
      String? cursor;
      for (var page = 0; page < 10; page++) {
        final uri = Uri.parse('$base/history').replace(
          queryParameters: {
            'limit': '100',
            if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          },
        );
        final response = await _client
            .get(
              uri,
              headers: {
                HttpHeaders.acceptHeader: 'application/json',
                HttpHeaders.authorizationHeader: 'Bearer $token',
              },
            )
            .timeout(const Duration(seconds: 15));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw appFailureFromResponse(response);
        }
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) break;
        final items = decoded['items'];
        if (items is! List || items.isEmpty) break;
        results.addAll(
          items.whereType<Map<String, dynamic>>().where(_isArtwork).map((item) {
            final title = _stringValue(item['title']) ?? 'Karya';
            final score = _asInt(item['score']);
            final itemType = item['type'] as String?;
            return HistoryArtwork(
              id: _stringValue(item['id']) ?? title,
              title: title,
              levelLabel: switch (itemType) {
                'sketch' || 'sketch_challenge' => 'Sketch Challenge',
                'story' => 'Sketch-to-Story',
                _ => 'Jelajah Cilik',
              },
              dateLabel: _date(item['created_at'] as String?),
              imageAssetPath: historyCoverAsset(type: itemType, title: title),
              imageUrl:
                  _stringValue(item['artwork_image_url']) ??
                  _stringValue(item['image_url']),
              type: itemType,
              earnedStars: _stars(itemType, item['stars_earned'], score),
              totalStars: 3,
            );
          }),
        );
        final nextCursor = decoded['next_cursor'];
        if (nextCursor is! String || nextCursor.isEmpty) break;
        cursor = nextCursor;
      }
      return results;
    } catch (error) {
      if (error is AppFailure) rethrow;
      throw const AppFailure(
        message: 'Riwayat gagal dimuat. Coba lagi.',
        isRetryable: true,
      );
    }
  }

  @override
  Future<void> deleteItem(HistoryArtwork artwork) =>
      _delete('/history/${artwork.type}/${artwork.id}');

  @override
  Future<void> deleteAll() => _delete('/history');

  Future<void> _delete(String path) async {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final http.Response response;
    try {
      response = await _client
          .delete(
            Uri.parse('$base$path'),
            headers: {
              HttpHeaders.acceptHeader: 'application/json',
              HttpHeaders.authorizationHeader: 'Bearer ${tokenProvider() ?? ''}',
            },
          )
          .timeout(const Duration(seconds: 15));
    } on Object {
      throw const AppFailure(
        message: 'Belum terhapus. Periksa jaringan, lalu coba lagi.',
        isRetryable: true,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw appFailureFromResponse(response);
    }
  }

  /// Jawaban salah di Jelajah Cilik bukan karya.
  static bool _isArtwork(Map<String, dynamic> item) =>
      item['type'] != 'explore' || _asInt(item['score']) > 0;

  /// Hanya tantangan menggambar yang dinilai dengan bintang.
  static int _stars(String? type, Object? stars, int score) {
    if (type != 'sketch' && type != 'sketch_challenge') return 0;
    if (stars is num) return stars.toInt().clamp(0, 3);
    // Server lama hanya mengirim skor.
    if (score > 15) return 3;
    if (score > 10) return 2;
    return score > 0 ? 1 : 0;
  }

  static int _asInt(Object? value) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? 0;

  String? _stringValue(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  String _date(String? value) {
    if (value == null) return '-';
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return '-';
    return '${date.day}/${date.month}/${date.year}';
  }
}
