import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/authentication/models/auth_session.dart';
import '../features/authentication/models/auth_user.dart';
import '../features/profile/models/profile_photo.dart';

/// Sesi aktif aplikasi (user + token akses + refresh token) dengan persistensi lokal.
class SessionStore extends ChangeNotifier {
  SessionStore({this.tokenRefresher});

  static const _kTokenKey = 'sketchoo_access_token';
  static const _kRefreshTokenKey = 'sketchoo_refresh_token';
  static const _kUserKey = 'sketchoo_auth_user';
  static const _kJoinedClassKey = 'sketchoo_joined_class_name';
  static const _kJoinedTeacherKey = 'sketchoo_joined_teacher_name';

  final Future<AuthSession> Function(String refreshToken)? tokenRefresher;

  AuthUser? _currentUser;
  String? _accessToken;
  String? _refreshToken;
  ProfilePhoto? _profilePhoto;
  String? _joinedClassName;
  String? _joinedTeacherName;
  Future<String?>? _refreshInFlight;

  AuthUser? get currentUser => _currentUser;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  ProfilePhoto? get profilePhoto => _profilePhoto;
  String? get joinedClassName => _joinedClassName;
  String? get joinedTeacherName => _joinedTeacherName;
  bool get isAuthenticated =>
      _accessToken != null && _accessToken!.isNotEmpty && _currentUser != null;

  String get displayName =>
      _currentUser?.name.isNotEmpty == true ? _currentUser!.name : 'Arka';

  /// Memulihkan sesi tersimpan dari penyimpanan lokal jika tersedia.
  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_kTokenKey);
      final refresh = prefs.getString(_kRefreshTokenKey);
      final userRaw = prefs.getString(_kUserKey);
      if (token == null || token.isEmpty || userRaw == null || userRaw.isEmpty) {
        return;
      }
      final userJson = jsonDecode(userRaw);
      if (userJson is! Map<String, dynamic>) return;
      final restoredUser = AuthUser.fromJson(userJson);
      if (!restoredUser.isLearner) {
        unawaited(_clearPersistedSession());
        return;
      }
      _currentUser = restoredUser;
      _accessToken = token;
      _refreshToken = refresh;
      _joinedClassName = prefs.getString(_kJoinedClassKey);
      _joinedTeacherName = prefs.getString(_kJoinedTeacherKey);
      if (_currentUser?.avatar != null && _currentUser!.avatar!.isNotEmpty) {
        _profilePhoto = ProfilePhoto.fromString(_currentUser!.avatar!);
      }
      notifyListeners();
    } on Object {
      // Abaikan jika penyimpanan lokal belum siap (mis. pada environment test).
    }
  }

  /// Memperbarui access token lewat refresh token (ter-deduplikasi jika paralel).
  Future<String?> refreshAccessToken() async {
    final refresher = tokenRefresher;
    final currentRefresh = _refreshToken;
    if (refresher == null || currentRefresh == null || currentRefresh.isEmpty) {
      return null;
    }

    if (_refreshInFlight != null) {
      return _refreshInFlight;
    }

    final future = () async {
      try {
        final session = await refresher(currentRefresh);
        if (session.accessToken == null || session.accessToken!.isEmpty) {
          return null;
        }
        setSession(
          user: session.user,
          accessToken: session.accessToken,
          refreshToken: session.refreshToken ?? currentRefresh,
        );
        return session.accessToken;
      } on Object {
        return null;
      } finally {
        _refreshInFlight = null;
      }
    }();

    _refreshInFlight = future;
    return future;
  }

  void setSession({
    required AuthUser user,
    String? accessToken,
    String? refreshToken,
  }) {
    if (!user.isLearner) {
      clear();
      return;
    }
    _currentUser = user;
    _accessToken = accessToken;
    if (refreshToken != null) {
      _refreshToken = refreshToken;
    }
    if (user.avatar != null && user.avatar!.isNotEmpty) {
      _profilePhoto = ProfilePhoto.fromString(user.avatar!);
    }
    notifyListeners();
    unawaited(
      _persistSession(
        user: user,
        accessToken: accessToken,
        refreshToken: _refreshToken,
      ),
    );
  }

  void setProfilePhoto(ProfilePhoto? photo) {
    _profilePhoto = photo;
    notifyListeners();
  }

  void setJoinedClassroom({
    required String className,
    required String teacherName,
  }) {
    _joinedClassName = className;
    _joinedTeacherName = teacherName;
    notifyListeners();
    unawaited(_persistJoinedClassroom(className, teacherName));
  }

  void setUser(AuthUser? user) {
    if (user != null && !user.isLearner) {
      clear();
      return;
    }
    _currentUser = user;
    if (user?.avatar != null && user!.avatar!.isNotEmpty) {
      _profilePhoto = ProfilePhoto.fromString(user.avatar!);
    }
    notifyListeners();
    if (user != null) {
      unawaited(
        _persistSession(
          user: user,
          accessToken: _accessToken,
          refreshToken: _refreshToken,
        ),
      );
    }
  }

  void clear() {
    _currentUser = null;
    _accessToken = null;
    _refreshToken = null;
    _profilePhoto = null;
    _joinedClassName = null;
    _joinedTeacherName = null;
    notifyListeners();
    unawaited(_clearPersistedSession());
  }

  Future<void> _persistJoinedClassroom(
    String className,
    String teacherName,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kJoinedClassKey, className);
      await prefs.setString(_kJoinedTeacherKey, teacherName);
    } on Object {
      // Abaikan kegagalan persistensi di environment test.
    }
  }

  Future<void> _persistSession({
    required AuthUser user,
    String? accessToken,
    String? refreshToken,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (accessToken != null && accessToken.isNotEmpty) {
        await prefs.setString(_kTokenKey, accessToken);
      } else {
        await prefs.remove(_kTokenKey);
      }
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await prefs.setString(_kRefreshTokenKey, refreshToken);
      } else {
        await prefs.remove(_kRefreshTokenKey);
      }
      await prefs.setString(_kUserKey, jsonEncode(user.toJson()));
    } on Object {
      // Abaikan kegagalan persistensi di environment test.
    }
  }

  Future<void> _clearPersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kTokenKey);
      await prefs.remove(_kRefreshTokenKey);
      await prefs.remove(_kUserKey);
      await prefs.remove(_kJoinedClassKey);
      await prefs.remove(_kJoinedTeacherKey);
    } on Object {
      // Abaikan kegagalan persistensi di environment test.
    }
  }
}
