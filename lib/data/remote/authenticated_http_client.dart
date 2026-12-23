import 'dart:io';

import 'package:http/http.dart' as http;

import '../../app/session_store.dart';

/// HTTP client wrapper yang otomatis me-refresh Bearer token saat menerima 401
/// lalu mengulang permintaan sekali untuk menjaga sesi anak tetap hidup.
class AuthenticatedHttpClient extends http.BaseClient {
  AuthenticatedHttpClient({
    required this.sessionStore,
    http.Client? inner,
  }) : _inner = inner ?? http.Client();

  final SessionStore sessionStore;
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final clonedForRetry = _cloneRequest(request);
    final response = await _inner.send(request);

    if (response.statusCode == HttpStatus.unauthorized &&
        clonedForRetry != null &&
        !request.url.path.contains('/auth/')) {
      final newToken = await sessionStore.refreshAccessToken();
      if (newToken != null && newToken.isNotEmpty) {
        await response.stream.drain<void>();
        clonedForRetry.headers[HttpHeaders.authorizationHeader] =
            'Bearer $newToken';
        return _inner.send(clonedForRetry);
      }
    }

    return response;
  }

  http.BaseRequest? _cloneRequest(http.BaseRequest request) {
    if (request is http.Request) {
      final copy = http.Request(request.method, request.url)
        ..followRedirects = request.followRedirects
        ..maxRedirects = request.maxRedirects
        ..persistentConnection = request.persistentConnection
        ..headers.addAll(request.headers)
        ..bodyBytes = request.bodyBytes;
      return copy;
    }
    return null;
  }

  @override
  void close() {
    _inner.close();
  }
}
