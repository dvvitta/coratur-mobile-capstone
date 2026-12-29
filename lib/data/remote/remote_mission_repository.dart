import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/asset_paths.dart';
import '../../core/errors/app_failure.dart';
import '../../features/jelajah/models/jelajah_stage_models.dart';
import '../../features/missions/models/mission_item.dart';
import '../../features/missions/repositories/mission_repository.dart';
import 'api_error.dart';

/// Mengambil daftar misi dari backend (`GET /api/v1/missions`).
///
/// Endpoint ini terproteksi, jadi setiap permintaan membawa Bearer access
/// token yang sedang aktif di sesi.
class RemoteMissionRepository implements MissionRepository {
  RemoteMissionRepository({
    required this.baseUrl,
    required this.tokenProvider,
    this.onFetched,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String? Function() tokenProvider;

  /// Dipanggil setiap kali daftar misi berhasil dimuat.
  final void Function(List<MissionItem> missions)? onFetched;
  final http.Client _client;

  static const _categoryByActivity = {
    'sketch_challenge': 'Sketch Challenge',
    'explore': 'Jelajah Cilik',
    'story': 'Sketch-to-Story',
    'mixed': 'Petualangan hari ini',
  };

  static const _iconByActivity = {
    'sketch_challenge': AssetPaths.missionPalette,
    'explore': AssetPaths.missionGames,
    'story': AssetPaths.missionStory,
    'mixed': AssetPaths.missionGames,
  };

  /// `icon_key` dari database dipetakan ke aset lokal yang tersedia.
  static const _iconByKey = {
    'apple': AssetPaths.missionApple,
    'sketch': AssetPaths.missionPalette,
    'palette': AssetPaths.missionPalette,
    'colors': AssetPaths.missionPalette,
    'games': AssetPaths.missionGames,
    'explore': AssetPaths.missionGames,
    'story': AssetPaths.missionStory,
    'letters': AssetPaths.jelajahKenaliHuruf,
    'counting': AssetPaths.jelajahHitungHewan,
    'puzzle': AssetPaths.jelajahSusunGambar,
  };

  /// `game_key` mengikuti `explore_questions.activity_type` di database.
  static const _gameByKey = {
    'object_recognition': JelajahFeatureKind.kenaliHuruf,
    'counting': JelajahFeatureKind.hitungHewan,
    'puzzle': JelajahFeatureKind.susunGambar,
  };

  @override
  Future<List<MissionItem>> fetchMissions() async {
    final token = tokenProvider();
    if (token == null || token.isEmpty) {
      throw const AppFailure(
        message: 'Sesi kamu sudah berakhir. Silakan masuk lagi.',
        code: 'UNAUTHENTICATED',
      );
    }

    final http.Response response;
    try {
      response = await _client
          .get(
            _missionsUri(),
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

    final List<MissionItem> missions;
    try {
      final decoded = jsonDecode(response.body);
      final items = decoded is Map<String, dynamic> ? decoded['items'] : null;
      if (items is! List) {
        return const [];
      }
      missions = items
          .whereType<Map<String, dynamic>>()
          .map(_toMission)
          .toList(growable: false);
    } catch (_) {
      throw const AppFailure(
        message: 'Data misi tidak bisa dibaca. Coba lagi.',
        isRetryable: true,
      );
    }
    onFetched?.call(missions);
    return missions;
  }

  Uri _missionsUri() {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$cleanBase/missions')
        .replace(queryParameters: {'limit': '50'});
  }

  MissionItem _toMission(Map<String, dynamic> json) {
    final activity = json['activity_type'] as String? ?? 'mixed';
    final status = switch (json['status']) {
      'completed' => MissionStatus.completed,
      'in_progress' => MissionStatus.inProgress,
      _ => MissionStatus.notStarted,
    };
    final target = _asInt(json['target']);
    final iconKey = json['icon_key'] as String?;
    final game = _gameByKey[json['game_key']];

    return MissionItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Misi',
      category:
          game?.title ??
          _categoryByActivity[activity] ?? 'Petualangan hari ini',
      currentProgress: _asInt(json['progress']),
      totalProgress: target > 0 ? target : 1,
      reward: _asInt(json['reward_points']),
      status: status,
      iconPath:
          _iconByKey[iconKey] ??
          _iconByActivity[activity] ??
          AssetPaths.missionGames,
      actionLabel: switch (status) {
        MissionStatus.completed => 'Selesai',
        MissionStatus.inProgress => 'Lanjut',
        MissionStatus.notStarted => 'Mulai',
      },
      activityType: activity,
      game: game,
      description: (json['description'] as String?) ?? '',
    );
  }

  static int _asInt(Object? value) {
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse('$value') ?? 0;
  }
}
