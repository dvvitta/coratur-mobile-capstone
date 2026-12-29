import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/errors/app_failure.dart';
import '../../features/badges/models/badge_catalog.dart';
import '../../features/badges/models/badge_item.dart';
import '../../features/badges/repositories/badge_repository.dart';
import 'api_error.dart';

/// Koleksi badge dari backend (`GET /badges` dan `POST /badges/check`).
class RemoteBadgeRepository implements BadgeRepository {
  RemoteBadgeRepository({
    required this.baseUrl,
    required this.tokenProvider,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String? Function() tokenProvider;
  final http.Client _client;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  Future<List<BadgeItem>> fetchBadges() async {
    final body = await _request('GET', '/badges');
    final rows = <String, Map<String, dynamic>>{
      for (final row in _list(body['items']).whereType<Map<String, dynamic>>())
        '${row['id']}': row,
    };
    return [
      for (final badge in badgeCatalog)
        _toItem(badge, rows[badge.id] ?? const {}),
    ];
  }

  @override
  Future<List<BadgeItem>> takeNewBadges() async {
    final body = await _request('POST', '/badges/check');
    final ids = _list(body['new_badges']).toSet();
    return [
      for (final badge in badgeCatalog)
        if (ids.contains(badge.id)) badge.toItem(owned: true),
    ];
  }

  BadgeItem _toItem(BadgeDefinition badge, Map<String, dynamic> row) {
    final current = (row['current'] as num?)?.toDouble() ?? 0;
    final target = (row['target'] as num?)?.toDouble() ?? 0;
    final date = DateTime.tryParse('${row['obtained_at']}')?.toLocal();
    return badge.toItem(
      owned: row['owned'] == true,
      obtainedDate: date == null
          ? null
          : '${date.day} ${_months[date.month - 1]} ${date.year}',
      progress: target > 0 ? (current / target).clamp(0.0, 1.0) : 0,
    );
  }

  static List<dynamic> _list(Object? value) => value is List ? value : const [];

  Future<Map<String, dynamic>> _request(String method, String path) async {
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
    final uri = Uri.parse('$cleanBase$path');
    final headers = {
      HttpHeaders.acceptHeader: 'application/json',
      HttpHeaders.authorizationHeader: 'Bearer $token',
    };

    final http.Response response;
    try {
      response = await (method == 'POST'
              ? _client.post(uri, headers: headers)
              : _client.get(uri, headers: headers))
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
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on Object {
      throw const AppFailure(
        message: 'Data badge tidak bisa dibaca. Coba lagi.',
        isRetryable: true,
      );
    }
  }
}
