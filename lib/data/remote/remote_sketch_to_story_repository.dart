import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../features/sketch_to_story/models/cerita_model.dart';
import '../../features/sketch_to_story/repositories/sketch_to_story_repository.dart';
import '../../features/sketch_to_story/services/gemini_story_service.dart';

/// Repository Sketch to Story yang memanggil endpoint backend
/// `POST /api/v1/sketch-to-story/generate`, dengan fallback otomatis ke
/// [GeminiStoryService] (atau mock) jika user belum login / server offline.
class RemoteSketchToStoryRepository implements SketchToStoryRepository {
  RemoteSketchToStoryRepository({
    required this.baseUrl,
    required this.tokenProvider,
    this.onStoryCreated,
    http.Client? client,
    GeminiStoryService? fallbackService,
  }) : _client = client ?? http.Client(),
       _fallbackService = fallbackService ?? GeminiStoryService();

  final String baseUrl;
  final String? Function() tokenProvider;

  /// Dipanggil setelah cerita dibuat oleh server (bukan cerita cadangan).
  final void Function()? onStoryCreated;
  final http.Client _client;
  final GeminiStoryService _fallbackService;

  @override
  Future<CeritaModel> generateStory(File imageFile) async {
    final token = tokenProvider()?.trim();
    final trimmedBase = baseUrl.trim();

    if (trimmedBase.isEmpty ||
        token == null ||
        token.isEmpty ||
        kIsWeb ||
        imageFile.path.isEmpty ||
        !imageFile.existsSync()) {
      return _fallbackService.generateStory(imageFile);
    }

    try {
      final cleanBase = trimmedBase.endsWith('/')
          ? trimmedBase.substring(0, trimmedBase.length - 1)
          : trimmedBase;
      final uri = Uri.parse('$cleanBase/sketch-to-story/generate');

      final request = http.MultipartRequest('POST', uri)
        ..headers[HttpHeaders.authorizationHeader] = 'Bearer $token'
        ..headers[HttpHeaders.acceptHeader] = 'application/json';

      final bytes = await imageFile.readAsBytes();
      final mime = _mediaTypeForPath(imageFile.path);
      final filename = imageFile.uri.pathSegments.isNotEmpty
          ? imageFile.uri.pathSegments.last
          : 'sketch.jpg';

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: filename,
          contentType: mime,
        ),
      );

      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final cerita = CeritaModel.fromJson(decoded, imageFile: imageFile);
        if (cerita.scenes.isNotEmpty) {
          onStoryCreated?.call();
          return cerita;
        }
      } else {
        debugPrint(
          '[RemoteSketchToStory] HTTP ${response.statusCode}: ${response.body}',
        );
      }
    } catch (error) {
      debugPrint('[RemoteSketchToStory] fallback because: $error');
    }

    return _fallbackService.generateStory(imageFile);
  }

  MediaType _mediaTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }
}
