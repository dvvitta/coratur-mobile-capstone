import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../data/mock/mock_auth_repository.dart';
import '../data/remote/api_error.dart';
import '../data/remote/authenticated_http_client.dart';
import '../data/remote/remote_auth_repository.dart';
import '../data/remote/remote_badge_repository.dart';
import '../data/remote/remote_explore_repository.dart';
import '../data/remote/remote_leaderboard_repository.dart';
import '../features/badges/controllers/badge_celebration_controller.dart';
import '../features/badges/repositories/badge_repository.dart';
import '../features/jelajah/repositories/explore_repository.dart';
import '../features/leaderboard/repositories/leaderboard_repository.dart';
import '../features/profile/models/profile_photo.dart';
import '../features/profile/repositories/progress_repository.dart';
import '../data/remote/remote_mission_repository.dart';
import '../data/remote/remote_notification_repository.dart';
import '../data/remote/remote_history_repository.dart';
import '../data/remote/remote_progress_repository.dart';
import '../features/notifications/repositories/notification_repository.dart';
import '../features/history/models/history_artwork_model.dart';
import '../features/history/repositories/history_repository.dart';
import '../data/remote/remote_sketch_challenge_complete_repository.dart';
import '../data/remote/remote_sketch_challenge_repository.dart';
import '../data/remote/remote_sketch_to_story_repository.dart';
import '../features/sketch_to_story/repositories/sketch_to_story_repository.dart';
import '../features/authentication/models/auth_user.dart';
import '../features/authentication/repositories/auth_repository.dart';
import '../features/authentication/services/remembered_email_store.dart';
import '../features/missions/repositories/mission_repository.dart';
import '../features/sketch_challenge/models/level_item_model.dart';
import '../features/sketch_challenge/models/sketch_challenge_models.dart';
import '../features/sketch_challenge/repositories/sketch_challenge_complete_repository.dart';
import '../features/sketch_challenge/repositories/sketch_challenge_repository.dart';
import 'session_store.dart';

/// Titik konfigurasi dependensi aplikasi.
enum AppEnvironment { mock, remote }

class AppDependencies {
  AppDependencies({
    required this.environment,
    required this.authRepository,
    required this.missionRepository,
    required this.historyRepository,
    required this.sketchChallengeLevelRepository,
    required this.sketchChallengeCompleteRepository,
    this.sketchToStoryRepository,
    this.progressRepository,
    this.badgeRepository,
    this.badgeCelebration,
    this.exploreRepository,
    this.notificationRepository,
    this.leaderboardRepository,
    this.rememberedEmailStore = const SharedPreferencesRememberedEmailStore(),
    this.apiBaseUrl = '',
    this.googleWebClientId = '',
    SessionStore? sessionStore,
    http.Client? client,
  })  : sessionStore = sessionStore ?? SessionStore(),
        _client = client ?? http.Client();

  final AppEnvironment environment;
  final AuthRepository authRepository;
  final MissionRepository missionRepository;
  final HistoryRepository historyRepository;
  final SketchChallengeLevelRepository sketchChallengeLevelRepository;
  final SketchChallengeCompleteRepository sketchChallengeCompleteRepository;
  final SketchToStoryRepository? sketchToStoryRepository;
  final ProgressRepository? progressRepository;
  final BadgeRepository? badgeRepository;

  /// Popup badge baru; null pada mode mock.
  final BadgeCelebrationController? badgeCelebration;
  final ExploreRepository? exploreRepository;
  final NotificationRepository? notificationRepository;
  final LeaderboardRepository? leaderboardRepository;
  final RememberedEmailStore rememberedEmailStore;
  final String apiBaseUrl;
  final String googleWebClientId;
  final SessionStore sessionStore;
  final http.Client _client;

  factory AppDependencies.mock({String? googleWebClientId}) {
    return AppDependencies(
      environment: AppEnvironment.mock,
      googleWebClientId: googleWebClientId ?? '',
      authRepository: const MockAuthRepository(),
      missionRepository: const MockMissionRepository(),
      historyRepository: _MockHistoryRepository(),
      sketchChallengeLevelRepository: _MockSketchChallengeLevelRepository(),
      sketchChallengeCompleteRepository:
          _MockSketchChallengeCompleteRepository(),
      rememberedEmailStore: InMemoryRememberedEmailStore(),
    );
  }

  factory AppDependencies.remote({
    required String apiBaseUrl,
    String? googleWebClientId,
  }) {
    final authRepository = RemoteAuthRepository(baseUrl: apiBaseUrl);
    final sessionStore = SessionStore(
      tokenRefresher: authRepository.refreshSession,
    );
    final authedClient = AuthenticatedHttpClient(sessionStore: sessionStore);
    final progressRepository = RemoteProgressRepository(
      baseUrl: apiBaseUrl,
      tokenProvider: () => sessionStore.accessToken,
      client: authedClient,
    );
    final badgeRepository = RemoteBadgeRepository(
      baseUrl: apiBaseUrl,
      tokenProvider: () => sessionStore.accessToken,
      client: authedClient,
    );
    final badgeCelebration = BadgeCelebrationController(
      repository: badgeRepository,
      userIdProvider: () => sessionStore.currentUser?.id,
    );
    final missionRepository = RemoteMissionRepository(
      baseUrl: apiBaseUrl,
      tokenProvider: () => sessionStore.accessToken,
      onFetched: badgeCelebration.observeMissions,
      client: authedClient,
    );
    badgeCelebration.missionRepository = missionRepository;
    // Popup milik akun lama tidak boleh muncul setelah keluar.
    sessionStore.addListener(() {
      if (!sessionStore.isAuthenticated) badgeCelebration.clear();
    });
    return AppDependencies(
      environment: AppEnvironment.remote,
      authRepository: authRepository,
      historyRepository: RemoteHistoryRepository(
        baseUrl: apiBaseUrl,
        tokenProvider: () => sessionStore.accessToken,
        client: authedClient,
      ),
      missionRepository: missionRepository,
      sketchChallengeLevelRepository: RemoteSketchChallengeLevelRepository(
        baseUrl: apiBaseUrl,
        tokenProvider: () => sessionStore.accessToken,
        client: authedClient,
      ),
      sketchChallengeCompleteRepository:
          RemoteSketchChallengeCompleteRepository(
            baseUrl: apiBaseUrl,
            tokenProvider: () => sessionStore.accessToken,
            onLevelCompleted: badgeCelebration.scheduleCheck,
            client: authedClient,
          ),
      sketchToStoryRepository: RemoteSketchToStoryRepository(
        baseUrl: apiBaseUrl,
        tokenProvider: () => sessionStore.accessToken,
        onStoryCreated: badgeCelebration.scheduleCheck,
        client: authedClient,
      ),
      progressRepository: progressRepository,
      badgeRepository: badgeRepository,
      badgeCelebration: badgeCelebration,
      exploreRepository: RemoteExploreRepository(
        baseUrl: apiBaseUrl,
        tokenProvider: () => sessionStore.accessToken,
        onCorrectAnswer: badgeCelebration.scheduleCheck,
        client: authedClient,
      ),
      notificationRepository: RemoteNotificationRepository(
        missionRepository: missionRepository,
        progressRepository: progressRepository,
      ),
      leaderboardRepository: RemoteLeaderboardRepository(
        progressRepository: progressRepository,
        userProvider: () => sessionStore.currentUser,
        profilePhotoProvider: () => sessionStore.profilePhoto,
        baseUrl: apiBaseUrl,
        tokenProvider: () => sessionStore.accessToken,
        client: authedClient,
      ),
      apiBaseUrl: apiBaseUrl,
      googleWebClientId: googleWebClientId ?? '',
      sessionStore: sessionStore,
      client: authedClient,
    );
  }

  factory AppDependencies.development({
    String? apiBaseUrl,
    String? googleWebClientId,
  }) {
    if (apiBaseUrl != null && apiBaseUrl.isNotEmpty) {
      return AppDependencies.remote(
        apiBaseUrl: apiBaseUrl,
        googleWebClientId: googleWebClientId,
      );
    }
    return AppDependencies.mock(googleWebClientId: googleWebClientId);
  }

  factory AppDependencies.production({
    required String apiBaseUrl,
    String? googleWebClientId,
  }) {
    return AppDependencies.remote(
      apiBaseUrl: apiBaseUrl,
      googleWebClientId: googleWebClientId,
    );
  }

  bool get isMock => environment == AppEnvironment.mock;

  /// Menghubungkan siswa ke kelas menggunakan kode 6-karakter dari guru.
  Future<Map<String, String>> joinClassroom(String code) async {
    final token = sessionStore.accessToken;
    final cleanBase = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    final response = await _client
        .post(
          Uri.parse('$cleanBase/classrooms/join'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'code': code}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final className = (data['classroom_name'] as String?) ?? 'Kelas';
      final teacherName =
          'Guru: ${(data['teacher_name'] as String?) ?? 'Guru Kelas'}';
      sessionStore.setJoinedClassroom(
        className: className,
        teacherName: teacherName,
      );
      return {'className': className, 'teacherName': teacherName};
    }
    throw appFailureFromResponse(response);
  }

  /// Nama dan password hanya bisa diganti pada akun yang tersimpan di server.
  bool get canEditAccount => apiBaseUrl.isNotEmpty;

  /// Mengganti nama akun di server, lalu di sesi.
  Future<void> updateName(String name) async {
    await _sendAccount('PATCH', '/users/me', {'name': name});
    final user = _userWithCurrentPhoto(name: name);
    if (user != null) sessionStore.setUser(user);
  }

  /// SessionStore memuat ulang foto dari data user, jadi foto yang baru
  /// diganti harus ikut dibawa.
  AuthUser? _userWithCurrentPhoto({String? name}) {
    final user = sessionStore.currentUser;
    if (user == null) return null;
    return AuthUser(
      id: user.id,
      name: name ?? user.name,
      email: user.email,
      avatar: sessionStore.profilePhoto?.toSerializedString() ?? user.avatar,
      role: user.role,
    );
  }

  /// Mengganti password. Sesi lama dicabut server, jadi token baru disimpan.
  Future<void> changePassword(String current, String next) async {
    final data = await _sendAccount('POST', '/users/me/password', {
      'current_password': current,
      'new_password': next,
    });
    final user = _userWithCurrentPhoto();
    final token = data['access_token'];
    if (user == null || token is! String) return;
    sessionStore.setSession(
      user: user,
      accessToken: token,
      refreshToken: data['refresh_token'] as String?,
    );
  }

  Future<Map<String, dynamic>> _sendAccount(
    String method,
    String path,
    Map<String, String> body,
  ) async {
    final base = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    final request = http.Request(method, Uri.parse('$base$path'))
      ..headers['Content-Type'] = 'application/json'
      ..headers['Authorization'] = 'Bearer ${sessionStore.accessToken ?? ''}'
      ..body = jsonEncode(body);
    final response = await http.Response.fromStream(
      await _client.send(request).timeout(const Duration(seconds: 15)),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw appFailureFromResponse(response);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Sinkronisasi foto profil aktif ke memori sesi dan backend (users/me).
  Future<void> updateProfilePhoto(ProfilePhoto photo) async {
    sessionStore.setProfilePhoto(photo);
    final token = sessionStore.accessToken;
    if (token == null || token.isEmpty || apiBaseUrl.isEmpty) return;

    final cleanBase = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;

    try {
      await _client
          .patch(
            Uri.parse('$cleanBase/users/me'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'avatar': photo.toSerializedString()}),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      // Kegagalan jaringan tidak membatalkan penyimpanan lokal di perangkat
    }
  }
}

// Fallback in-memory untuk mode mock / test — level 1 active, sisanya locked
class _MockHistoryRepository implements HistoryRepository {
  @override
  Future<List<HistoryArtwork>> fetchHistory() async => const [];

  @override
  Future<void> deleteItem(HistoryArtwork artwork) async {}

  @override
  Future<void> deleteAll() async {}
}

class _MockSketchChallengeLevelRepository
    implements SketchChallengeLevelRepository {
  @override
  Future<List<LevelItem>> fetchLevels() async => const [
    LevelItem(
      levelNumber: 1,
      title: 'Bebek',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.active,
      promptId: 'bebek',
      xRatio: 0.58,
      yRatio: 0.84,
    ),
    LevelItem(
      levelNumber: 2,
      title: 'Kucing',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.locked,
      promptId: 'kucing',
      xRatio: 0.30,
      yRatio: 0.70,
    ),
    LevelItem(
      levelNumber: 3,
      title: 'Ikan',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.locked,
      promptId: 'ikan',
      xRatio: 0.56,
      yRatio: 0.58,
    ),
    LevelItem(
      levelNumber: 4,
      title: 'Kupu-Kupu',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.locked,
      promptId: 'kupu_kupu',
      xRatio: 0.28,
      yRatio: 0.45,
    ),
    LevelItem(
      levelNumber: 5,
      title: 'Kura-Kura',
      subtitle: 'Sampai 20 EXP',
      status: LevelStatus.locked,
      promptId: 'kura_kura',
      xRatio: 0.58,
      yRatio: 0.32,
    ),
  ];
}

class _MockSketchChallengeCompleteRepository
    implements SketchChallengeCompleteRepository {
  @override
  Future<SketchCompleteResult> completeLevel({
    required String levelId,
    required int strokeCount,
    required int totalPoints,
    required int durationSeconds,
    required List<SketchTrace> strokes,
    String? artworkImageUrl,
  }) async => const SketchCompleteResult(
    starsEarned: 3,
    scoreAdded: 20,
    totalStars: 20,
    unlockedLevelId: null,
    feedbackMessage: 'Wah, hebat sekali! Kamu berhasil!',
  );

  @override
  Future<void> uploadArtwork({
    required String submissionId,
    required Uint8List pngBytes,
  }) async {}
}
