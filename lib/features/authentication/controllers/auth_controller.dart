import '../../../core/constants/app_routes.dart';
import '../../../core/errors/app_failure.dart';
import '../models/auth_submit_outcome.dart';
import '../models/auth_tab.dart';
import '../models/auth_user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/google_auth_repository.dart';

class AuthController {
  AuthController({
    required this.repository,
    this.onUserAuthenticated,
    this.onSessionAuthenticated,
  });

  final AuthRepository repository;

  /// Dipanggil setelah login/daftar berhasil, membawa token akses bila ada.
  final void Function(AuthUser user, String? accessToken)? onUserAuthenticated;

  /// Callback sesi lengkap termasuk refresh token jika tersedia.
  final void Function(AuthUser user, String? accessToken, String? refreshToken)?
  onSessionAuthenticated;

  String? validateName(String value) {
    if (value.trim().isEmpty) {
      return 'Nama pendamping wajib diisi';
    }
    return null;
  }

  String? validateEmail(String value) {
    final email = value.trim();
    if (email.isEmpty) {
      return 'Email wajib diisi';
    }
    if (!email.contains('@') || !email.contains('.')) {
      return 'Masukkan email yang valid';
    }
    return null;
  }

  String? validatePassword(String value) {
    if (value.isEmpty) {
      return 'Password wajib diisi';
    }
    if (value.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  /// Backend mewajibkan minimal 8 karakter saat pendaftaran akun baru.
  String? validateRegisterPassword(String value) {
    if (value.isEmpty) {
      return 'Password wajib diisi';
    }
    if (value.length < 8) {
      return 'Password minimal 8 karakter';
    }
    return null;
  }

  String? validateConfirmPassword(String value, String originalPassword) {
    if (value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (value != originalPassword) {
      return 'Password tidak cocok';
    }
    return null;
  }

  Future<AuthSubmitOutcome> submit({
    required AuthTab tab,
    required String name,
    required String email,
    required String password,
    String? confirmPassword,
    required bool rememberMe,
  }) async {
    try {
      if (tab == AuthTab.login) {
        final session = await repository.login(
          email: email.trim(),
          password: password,
          rememberMe: rememberMe,
        );
        _assertMobileLearner(session.user);
        onUserAuthenticated?.call(session.user, session.accessToken);
        onSessionAuthenticated?.call(
          session.user,
          session.accessToken,
          session.refreshToken,
        );
        return const AuthSubmitOutcome();
      }

      if (confirmPassword != null && confirmPassword != password) {
        throw const AppFailure(message: 'Password tidak cocok');
      }

      final result = await repository.register(
        name: name.trim(),
        email: email.trim(),
        password: password,
      );

      // Akun baru belum punya sesi selama email belum diverifikasi.
      if (result.requiresEmailConfirmation) {
        return AuthSubmitOutcome(
          requiresEmailConfirmation: true,
          email: email.trim(),
        );
      }

      final user = result.user;
      if (user != null) {
        onUserAuthenticated?.call(user, result.accessToken);
        onSessionAuthenticated?.call(
          user,
          result.accessToken,
          result.refreshToken,
        );
      }
      return const AuthSubmitOutcome();
    } on AppFailure {
      rethrow;
    } on Object {
      throw const AppFailure(
        message: 'Tidak bisa masuk sekarang. Coba lagi ya.',
        isRetryable: true,
      );
    }
  }

  Future<void> signInWithGoogle({required String idToken}) async {
    final repository = this.repository;
    if (repository is! GoogleAuthRepository) {
      throw const AppFailure(
        message: 'Login Google belum tersedia pada konfigurasi ini.',
      );
    }
    try {
      final session = await (repository as GoogleAuthRepository)
          .loginWithGoogle(idToken: idToken);
      _assertMobileLearner(session.user);
      onUserAuthenticated?.call(session.user, session.accessToken);
      onSessionAuthenticated?.call(
        session.user,
        session.accessToken,
        session.refreshToken,
      );
    } on AppFailure {
      rethrow;
    } on Object {
      throw const AppFailure(
        message: 'Login Google gagal. Coba lagi.',
        isRetryable: true,
      );
    }
  }

  void _assertMobileLearner(AuthUser user) {
    if (!user.isLearner) {
      throw const AppFailure(
        message:
            'Akun admin atau superadmin hanya dapat masuk melalui portal web SKETCHOO.',
        code: 'ROLE_NOT_ALLOWED',
      );
    }
  }

  String get homeRoute => AppRoutes.home;
  String get forgotPasswordRoute => AppRoutes.forgotPassword;
  String get onboardingRoute => AppRoutes.onboarding;
}
