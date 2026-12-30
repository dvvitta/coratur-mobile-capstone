import 'package:flutter/material.dart';

import '../core/constants/app_routes.dart';
import '../core/widgets/curator_bottom_nav.dart';
import '../core/widgets/structure_placeholder_page.dart';
import '../features/authentication/controllers/auth_controller.dart';
import '../features/authentication/models/auth_tab.dart';
import '../features/authentication/screens/auth_screen.dart';
import '../features/authentication/screens/forgot_password_screen.dart';
import '../features/authentication/screens/new_password_screen.dart';
import '../features/authentication/screens/verify_email_screen.dart';
import '../features/authentication/screens/verify_reset_code_screen.dart';
import '../features/jelajah/models/jelajah_stage_models.dart';
import '../features/jelajah/screens/hitung_hewan_screen.dart';
import '../features/jelajah/screens/jelajah_screen.dart';
import '../features/jelajah/screens/jelajah_stage_level_screen.dart';
import '../features/jelajah/screens/kenali_huruf_screen.dart';
import '../features/jelajah/screens/susun_gambar_screen.dart';
import '../features/jelajah/services/jelajah_progress_service.dart';
import '../features/main/screens/main_navigation_shell.dart';
import '../features/badges/repositories/badge_repository.dart';
import '../features/badges/screens/badge_collection_screen.dart';
import '../features/leaderboard/repositories/leaderboard_repository.dart';
import '../features/missions/repositories/mission_repository.dart';
import '../features/missions/screens/missions_screen.dart';
import '../features/notifications/repositories/notification_repository.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/profile/screens/help_screen.dart';
import '../features/sketch_challenge/models/sketch_challenge_models.dart';
import '../features/sketch_challenge/screens/sketch_challenge_level_screen.dart';
import '../features/sketch_challenge/screens/sketch_challenge_result_screen.dart';
import '../features/sketch_challenge/screens/sketch_challenge_screen.dart';
import '../features/sketch_to_story/screens/canvas_sketch_to_story_screen.dart';
import '../features/sketch_to_story/screens/sketch_to_story_screen.dart';
import '../features/sketch_to_story/models/cerita_model.dart';
import '../features/sketch_to_story/screens/cerita_screen.dart';
import '../features/sketch_to_story/screens/hasil_sketch_to_story_screen.dart';
import '../features/sketch_to_story/screens/memproses_gambar_screen.dart';
import '../features/sketch_to_story/screens/upload_gambar_screen.dart';
import '../features/splash/screens/splash_screen.dart';
import 'app_dependencies.dart';

/// Peta rute konseptual. Halaman penuh belum diimplementasikan;
/// setiap rute mengarah ke placeholder struktur sampai UI dibuat.
class AppRouter {
  const AppRouter({this.dependencies});

  final AppDependencies? dependencies;

  String get initialRoute => AppRoutes.splash;

  static List<DrawnLine> _mockLines() {
    // Simple butterfly-ish shape for preview
    final lines = <DrawnLine>[];
    final color = const Color(0xFF7C4DFF);
    // Left wing
    lines.add(DrawnLine(points: [
      const Offset(80, 180), const Offset(60, 140), const Offset(50, 100),
      const Offset(80, 80), const Offset(120, 90), const Offset(150, 120),
      const Offset(160, 160), const Offset(150, 190), const Offset(130, 200),
    ], color: color, strokeWidth: 5));
    // Right wing
    lines.add(DrawnLine(points: [
      const Offset(200, 160), const Offset(210, 120), const Offset(230, 90),
      const Offset(260, 80), const Offset(290, 100), const Offset(300, 140),
      const Offset(280, 180), const Offset(250, 200), const Offset(220, 195),
    ], color: color, strokeWidth: 5));
    // Body
    lines.add(DrawnLine(points: [
      const Offset(170, 130), const Offset(172, 160), const Offset(174, 190),
      const Offset(176, 220), const Offset(178, 240),
    ], color: const Color(0xFFF472B6), strokeWidth: 4));
    return lines;
  }

  AuthController? _authController() {
    final current = dependencies;
    if (current == null) return null;
    return AuthController(
      repository: current.authRepository,
      onSessionAuthenticated: (user, accessToken, refreshToken) =>
          current.sessionStore.setSession(
            user: user,
            accessToken: accessToken,
            refreshToken: refreshToken,
          ),
    );
  }

  Widget _mainRoute(int initialIndex) {
    final current = dependencies;
    return AnimatedBuilder(
      animation: current?.sessionStore ?? Listenable.merge([]),
      builder: (context, child) => MainNavigationShell(
        initialIndex: initialIndex,
        userName: current?.sessionStore.displayName,
        profilePhoto: current?.sessionStore.profilePhoto,
        onProfilePhotoChanged: (photo) => current?.updateProfilePhoto(photo),
        missionRepository:
            current?.missionRepository ?? const MockMissionRepository(),
        historyRepository: current?.historyRepository,
        leaderboardRepository:
            current?.leaderboardRepository ?? const MockLeaderboardRepository(),
        progressRepository: current?.progressRepository,
        badgeRepository:
            current?.badgeRepository ?? const MockBadgeRepository(),
        onLogout: () => current?.sessionStore.clear(),
        onJoinClassroom: current != null && current.apiBaseUrl.isNotEmpty
            ? (code) => current.joinClassroom(code)
            : null,
        onChangeName: current != null && current.canEditAccount
            ? current.updateName
            : null,
        onChangePassword: current != null && current.canEditAccount
            ? current.changePassword
            : null,
        initialJoinedClassName: current?.sessionStore.joinedClassName,
        initialJoinedTeacherName: current?.sessionStore.joinedTeacherName,
      ),
    );
  }

  Map<String, WidgetBuilder> get routes => {
    AppRoutes.splash: (_) => const SplashScreen(),
    AppRoutes.onboarding: (_) => const OnboardingScreen(),
    AppRoutes.login: (context) => AuthScreen(
      initialEmail: ModalRoute.of(context)?.settings.arguments as String?,
      rememberedEmailStore: dependencies?.rememberedEmailStore,
      controller: _authController(),
      googleWebClientId: dependencies?.googleWebClientId,
    ),
    AppRoutes.register: (_) => AuthScreen(
      initialTab: AuthTab.register,
      controller: _authController(),
      googleWebClientId: dependencies?.googleWebClientId,
    ),
    AppRoutes.verifyEmail: (context) {
      final email = ModalRoute.of(context)?.settings.arguments as String?;
      return VerifyEmailScreen(
        email: email ?? '',
        authRepository: dependencies?.authRepository,
      );
    },
    AppRoutes.forgotPassword: (_) =>
        ForgotPasswordScreen(authRepository: dependencies?.authRepository),
    AppRoutes.verifyResetCode: (context) {
      final email = ModalRoute.of(context)?.settings.arguments as String?;
      return VerifyResetCodeScreen(
        email: email ?? '',
        authRepository: dependencies?.authRepository,
      );
    },
    AppRoutes.newPassword: (context) => NewPasswordScreen(
      resetToken: ModalRoute.of(context)?.settings.arguments as String? ?? '',
      authRepository: dependencies?.authRepository,
    ),
    AppRoutes.home: (_) => _mainRoute(NavIndex.home),
    AppRoutes.notifications: (_) => NotificationsScreen(
      repository:
          dependencies?.notificationRepository ??
          const MockNotificationRepository(),
    ),
    AppRoutes.leaderboard: (_) => _mainRoute(NavIndex.leaderboard),
    AppRoutes.missions: (_) => MissionsScreen(
      repository:
          dependencies?.missionRepository ?? const MockMissionRepository(),
    ),
    AppRoutes.sketchChallenge: (context) {
      final promptId = ModalRoute.of(context)?.settings.arguments as String?;
      return SketchChallengeScreen(
        initialPromptId: promptId,
        completeRepository: dependencies?.sketchChallengeCompleteRepository,
      );
    },
    AppRoutes.sketchChallengeLevels: (_) => SketchChallengeLevelScreen(
      repository: dependencies?.sketchChallengeLevelRepository,
      progressRepository: dependencies?.progressRepository,
    ),
    AppRoutes.jelajahCilik: (_) => JelajahScreen(
      exploreRepository: dependencies?.exploreRepository,
      progressService: JelajahProgressService(
        historyRepository: dependencies?.historyRepository,
        exploreRepository: dependencies?.exploreRepository,
        userIdProvider: () => dependencies?.sessionStore.currentUser?.id,
      ),
    ),
    AppRoutes.jelajahStageLevels: (context) {
      final feature =
          ModalRoute.of(context)?.settings.arguments as JelajahFeatureKind?;
      return JelajahStageLevelScreen(
        feature: feature ?? JelajahFeatureKind.hitungHewan,
        exploreRepository: dependencies?.exploreRepository,
        progressRepository: dependencies?.progressRepository,
        progressService: JelajahProgressService(
          historyRepository: dependencies?.historyRepository,
          exploreRepository: dependencies?.exploreRepository,
          userIdProvider: () => dependencies?.sessionStore.currentUser?.id,
        ),
      );
    },
    AppRoutes.hitungHewan: (_) => HitungHewanScreen(
      exploreRepository: dependencies?.exploreRepository,
    ),
    AppRoutes.kenaliHuruf: (_) => KenaliHurufScreen(
      exploreRepository: dependencies?.exploreRepository,
    ),
    AppRoutes.susunGambar: (_) => SusunGambarScreen(
      exploreRepository: dependencies?.exploreRepository,
    ),
    AppRoutes.sketchToStory: (_) => const SketchToStoryScreen(),
    AppRoutes.canvasSketchToStory: (_) => const CanvasSketchToStoryScreen(),
    AppRoutes.uploadGambar: (_) => const UploadGambarScreen(),
    AppRoutes.memprosesGambar: (context) {
      final imageFile =
          ModalRoute.of(context)?.settings.arguments as dynamic;
      return MemprosesGambarScreen(
        imageFile: imageFile,
        repository: dependencies?.sketchToStoryRepository,
        onStoryReady: (cerita) {
          Navigator.of(context).pushReplacementNamed(
            AppRoutes.hasilSketchToStory,
            arguments: cerita,
          );
        },
      );
    },
    AppRoutes.hasilSketchToStory: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is CeritaModel) {
        return HasilSketchToStoryScreen(
          imageFile: args.imageFile,
          cerita: args,
        );
      }
      return HasilSketchToStoryScreen(imageFile: args as dynamic);
    },
    AppRoutes.ceritaSketchToStory: (context) {
      final cerita =
          ModalRoute.of(context)?.settings.arguments as CeritaModel?;
      return CeritaScreen(
        cerita: cerita ?? CeritaModel.mock(),
      );
    },
    AppRoutes.history: (_) => _mainRoute(NavIndex.history),
    AppRoutes.profile: (_) => _mainRoute(NavIndex.profile),
    AppRoutes.help: (_) => const HelpScreen(),
    AppRoutes.badges: (_) => BadgeCollectionScreen(
      repository:
          dependencies?.badgeRepository ?? const MockBadgeRepository(),
    ),
    AppRoutes.teacher: (_) => const StructurePlaceholderPage(
      title: 'Area Guru',
      routeName: AppRoutes.teacher,
    ),
    AppRoutes.previewSketchResult: (_) => SketchChallengeResultScreen(
      prompt: const SketchChallengePrompt(
        id: 'kupu_kupu',
        title: 'Kupu-Kupu',
        instruction: 'Ikuti garis putus - putus, gambar\nkupu-kupu!',
        stepText: '4/5',
      ),
      lines: _mockLines(),
      canvasSize: const Size(360, 360),
      scoreAdded: 30,
      starsEarned: 3,
      feedbackMessage: 'Kupu-kupumu sudah jadi!',
      onNext: null,
      onRetry: null,
    ),
  };
}
