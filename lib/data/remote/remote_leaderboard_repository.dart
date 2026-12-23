import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/asset_paths.dart';
import '../../features/authentication/models/auth_user.dart';
import '../../features/leaderboard/models/leaderboard_entry.dart';
import '../../features/leaderboard/repositories/leaderboard_repository.dart';
import '../../features/profile/models/profile_photo.dart';
import '../../features/profile/repositories/progress_repository.dart';

/// Mengambil data papan peringkat dari endpoint backend `GET /api/v1/leaderboard`,
/// dengan fallback ke `GET /api/v1/progress/summary` untuk akun aktif bila
/// server belum menayangkan route `/leaderboard`.
class RemoteLeaderboardRepository implements LeaderboardRepository {
  RemoteLeaderboardRepository({
    required this.progressRepository,
    required this.userProvider,
    required this.profilePhotoProvider,
    this.baseUrl = '',
    this.tokenProvider,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final ProgressRepository progressRepository;
  final AuthUser? Function() userProvider;
  final ProfilePhoto? Function() profilePhotoProvider;
  final String baseUrl;
  final String? Function()? tokenProvider;
  final http.Client _client;

  @override
  Future<List<LeaderboardEntry>> fetchGlobal() => _fetchRemoteOrFallback();

  @override
  Future<List<LeaderboardEntry>> fetchFriends() => _fetchRemoteOrFallback();

  Future<List<LeaderboardEntry>> _fetchRemoteOrFallback() async {
    final token = tokenProvider?.call();
    final cleanBase = baseUrl.trim().endsWith('/')
        ? baseUrl.trim().substring(0, baseUrl.trim().length - 1)
        : baseUrl.trim();

    if (cleanBase.isNotEmpty && token != null && token.isNotEmpty) {
      try {
        final response = await _client
            .get(
              Uri.parse('$cleanBase/leaderboard'),
              headers: {
                HttpHeaders.acceptHeader: 'application/json',
                HttpHeaders.authorizationHeader: 'Bearer $token',
              },
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          final items = decoded is Map<String, dynamic> ? decoded['items'] : null;
          if (items is List && items.isNotEmpty) {
            return items
                .whereType<Map<String, dynamic>>()
                .toList(growable: false)
                .asMap()
                .entries
                .map((entry) {
                  final row = entry.value;
                  final idx = entry.key;
                  final rank = (row['rank'] as num?)?.toInt() ?? (idx + 1);
                  final avatarRaw = row['avatar'] as String?;
                  final photo = (avatarRaw != null && avatarRaw.isNotEmpty)
                      ? ProfilePhoto.fromString(avatarRaw)
                      : null;
                  final avatarAsset =
                      (photo != null &&
                          !photo.isCustom &&
                          photo.assetPath != null)
                      ? photo.assetPath!
                      : AssetPaths.avatarDinosaurus;
                  return LeaderboardEntry(
                    rank: rank,
                    name: (row['name'] as String?) ?? 'Pelajar',
                    score: (row['score'] as num?)?.toInt() ?? 0,
                    avatarIndex: idx % 8,
                    avatarAsset: avatarAsset,
                    isCurrentUser: row['is_current_user'] == true,
                  );
                })
                .toList(growable: false);
          }
        }
      } on Object {
        // Fallback ke summary akun aktif.
      }
    }

    return _fetchCurrentUserBoard();
  }

  Future<List<LeaderboardEntry>> _fetchCurrentUserBoard() async {
    final user = userProvider();
    final photo = profilePhotoProvider();
    final summary = await progressRepository.fetchSummary();

    final displayName =
        (user?.name.trim().isNotEmpty == true) ? user!.name.trim() : 'Kamu';
    final avatarAsset =
        (photo != null && !photo.isCustom && photo.assetPath != null)
            ? photo.assetPath!
            : AssetPaths.avatarDinosaurus;

    return [
      LeaderboardEntry(
        rank: 1,
        name: displayName,
        score: summary.totalPoints,
        avatarIndex: 0,
        avatarAsset: avatarAsset,
        isCurrentUser: true,
      ),
    ];
  }
}
