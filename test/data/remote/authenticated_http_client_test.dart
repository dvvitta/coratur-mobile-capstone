import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sketchoo/app/session_store.dart';
import 'package:sketchoo/data/remote/authenticated_http_client.dart';
import 'package:sketchoo/features/authentication/models/auth_session.dart';
import 'package:sketchoo/features/authentication/models/auth_user.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AuthenticatedHttpClient refreshes token once on 401 and retries request', () async {
    var refreshCount = 0;
    const user = AuthUser(id: 'u1', name: 'Budi', email: 'budi@test.id');
    final store = SessionStore(
      tokenRefresher: (refreshToken) async {
        expect(refreshToken, 'refresh-1');
        refreshCount++;
        return const AuthSession(
          user: user,
          accessToken: 'access-2',
          refreshToken: 'refresh-2',
        );
      },
    );
    store.setSession(
      user: user,
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
    );

    var attempts = 0;
    final inner = MockClient((request) async {
      attempts++;
      if (attempts == 1) {
        expect(request.headers['authorization'], 'Bearer access-1');
        return http.Response('{"error":{"code":"UNAUTHENTICATED"}}', 401);
      }
      expect(request.headers['authorization'], 'Bearer access-2');
      return http.Response(jsonEncode({'ok': true}), 200);
    });

    final client = AuthenticatedHttpClient(sessionStore: store, inner: inner);
    final res = await client.get(
      Uri.parse('https://api.strkom.id/api/v1/missions'),
      headers: {'Authorization': 'Bearer access-1'},
    );

    expect(res.statusCode, 200);
    expect(attempts, 2);
    expect(refreshCount, 1);
    expect(store.accessToken, 'access-2');
    expect(store.refreshToken, 'refresh-2');
  });
}
