import 'auth_user.dart';

/// Sesi login aktif dari backend: profil user + token akses & refresh token.
class AuthSession {
  const AuthSession({
    required this.user,
    this.accessToken,
    this.refreshToken,
  });

  final AuthUser user;
  final String? accessToken;
  final String? refreshToken;
}
