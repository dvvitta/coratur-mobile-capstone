import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sketchoo/app/app_dependencies.dart';
import 'package:sketchoo/app/session_store.dart';
import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/core/errors/app_failure.dart';
import 'package:sketchoo/data/mock/mock_auth_repository.dart';
import 'package:sketchoo/features/authentication/models/auth_user.dart';
import 'package:sketchoo/features/authentication/screens/new_password_screen.dart';
import 'package:sketchoo/features/history/models/history_artwork_model.dart';
import 'package:sketchoo/features/history/repositories/history_repository.dart';
import 'package:sketchoo/features/history/screens/history_screen.dart';
import 'package:sketchoo/features/profile/models/profile_photo.dart';
import 'package:sketchoo/features/profile/screens/profile_screen.dart';

class _RecordingAuth extends MockAuthRepository {
  _RecordingAuth();
  final resets = <(String, String)>[];

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async => resets.add((resetToken, newPassword));
}

class _FakeHistory implements HistoryRepository {
  var pending = Completer<List<HistoryArtwork>>();
  @override
  Future<List<HistoryArtwork>> fetchHistory() => pending.future;
  @override
  Future<void> deleteItem(HistoryArtwork artwork) async {}
  @override
  Future<void> deleteAll() async {}
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('ganti nama dari Profil', (tester) async {
    phone(tester);
    String? saved;
    await tester.pumpWidget(
      MaterialApp(home: ProfileScreen(onChangeName: (name) async => saved = name)),
    );
    await tester.tap(find.byKey(const Key('profile_edit_name_button')));
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byKey(const Key('edit_name_field')),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(field, '   ');
    await tester.tap(find.byKey(const Key('account_form_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi'), findsOneWidget);

    await tester.enterText(field, ' Budi ');
    await tester.tap(find.byKey(const Key('account_form_submit')));
    await tester.pumpAndSettle();
    expect(saved, 'Budi');
    expect(find.text('Nama berhasil diganti'), findsOneWidget);
  });

  testWidgets('ganti password: validasi, pesan server, lalu berhasil', (
    tester,
  ) async {
    phone(tester);
    final calls = <(String, String)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          onChangePassword: (current, next) async {
            calls.add((current, next));
            if (current == 'Salah123') {
              throw const AppFailure(message: 'Password lama salah.');
            }
          },
        ),
      ),
    );
    final menu = find.byKey(const Key('profile_change_password'));
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pumpAndSettle();

    Future<void> fill(String current, String next, String confirm) async {
      for (final (key, text) in [
        ('current_password_field', current),
        ('next_password_field', next),
        ('confirm_password_field', confirm),
      ]) {
        await tester.enterText(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(TextFormField),
          ),
          text,
        );
      }
      await tester.tap(find.byKey(const Key('account_form_submit')));
      await tester.pumpAndSettle();
    }

    await fill('Lama1234', 'semuakecil1', 'beda');
    expect(find.text('Pakai huruf besar, huruf kecil, dan angka'), findsOne);
    expect(find.text('Password tidak cocok'), findsOne);
    expect(calls, isEmpty);

    await fill('Salah123', 'Baru1234', 'Baru1234');
    expect(find.text('Password lama salah.'), findsOne);

    await fill('Lama1234', 'Baru1234', 'Baru1234');
    expect(calls.last, ('Lama1234', 'Baru1234'));
    expect(find.text('Password berhasil diganti'), findsOne);
  });

  test('token baru disimpan dan foto profil tidak kembali ke yang lama', () async {
    final requests = <http.Request>[];
    final session = SessionStore()
      ..setSession(
        user: const AuthUser(id: '1', name: 'Arka', email: 'a@b.c'),
        accessToken: 'lama',
        refreshToken: 'lama-r',
      );
    final mock = AppDependencies.mock();
    final dependencies = AppDependencies(
      environment: AppEnvironment.remote,
      authRepository: mock.authRepository,
      missionRepository: mock.missionRepository,
      historyRepository: mock.historyRepository,
      sketchChallengeLevelRepository: mock.sketchChallengeLevelRepository,
      sketchChallengeCompleteRepository: mock.sketchChallengeCompleteRepository,
      apiBaseUrl: 'http://x/',
      sessionStore: session,
      client: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode({'access_token': 'baru', 'refresh_token': 'baru-r'}),
          200,
        );
      }),
    );
    session.setProfilePhoto(ProfilePhoto.fallback);

    await dependencies.updateName('Budi');
    expect(session.displayName, 'Budi');
    expect(session.profilePhoto?.assetPath, ProfilePhoto.fallback.assetPath);

    await dependencies.changePassword('Lama1234', 'Baru1234');
    expect(session.accessToken, 'baru');
    expect(session.refreshToken, 'baru-r');
    expect(session.displayName, 'Budi');
    expect(requests.map((r) => '${r.method} ${r.url.path}'), [
      'PATCH /users/me',
      'POST /users/me/password',
    ]);
  });

  testWidgets('Lupa Password meminta password baru lalu kembali ke login', (
    tester,
  ) async {
    phone(tester);
    final auth = _RecordingAuth();
    await tester.pumpWidget(
      MaterialApp(
        home: NewPasswordScreen(resetToken: 'token', authRepository: auth),
        routes: {AppRoutes.login: (_) => const Scaffold(body: Text('Login'))},
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Baru1234');
    await tester.enterText(fields.at(1), 'Baru1234');
    await tester.tap(find.byKey(const Key('new_password_submit')));
    await tester.pumpAndSettle();
    expect(auth.resets, [('token', 'Baru1234')]);
    expect(find.text('Login'), findsOne);
  });

  testWidgets('History menampilkan loader, lalu bisa dicoba lagi saat gagal', (
    tester,
  ) async {
    phone(tester);
    final repository = _FakeHistory();
    await tester.pumpWidget(
      MaterialApp(home: HistoryScreen(repository: repository)),
    );
    await tester.pump();
    expect(find.text('Mengambil karyamu...'), findsOne);

    repository.pending.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Mengambil karyamu...'), findsNothing);

    repository.pending = Completer()..complete(const []);
    await tester.tap(find.byKey(const Key('history_retry')));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada karya, nih!'), findsOne);
  });
}
