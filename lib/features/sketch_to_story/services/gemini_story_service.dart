import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/cerita_model.dart';

/// Service untuk menghasilkan cerita anak interaktif + metadata gerak
/// dari gambar anak menggunakan Gemini Multimodal API (Structured Output).
///
/// Jika `GEMINI_API_KEY` belum diset, file gambar kosong, atau terjadi
/// kegagalan jaringan/parsing, service ini otomatis melakukan fallback ke
/// [CeritaModel.mock] agar alur aplikasi tetap berjalan lancar.
class GeminiStoryService {
  GeminiStoryService({
    http.Client? client,
    this.apiKeyOverride,
    this.model = 'gemini-2.5-flash',
  }) : _client = client ?? http.Client();

  static const _keyCooldown = Duration(seconds: 60);

  final http.Client _client;
  final String? apiKeyOverride;
  final String model;
  final _cooldownUntil = <String, DateTime>{};

  List<String> _resolveApiKeys() {
    final override = apiKeyOverride?.trim();
    final rawSources = <String>[
      if (override != null && override.isNotEmpty) override,
      if (override == null && dotenv.isInitialized) ...[
        if (dotenv.env['GEMINI_API_KEY'] != null) dotenv.env['GEMINI_API_KEY']!,
        if (dotenv.env['GEMINI_API_KEYS'] != null)
          dotenv.env['GEMINI_API_KEYS']!,
        for (var i = 1; i <= 10; i++)
          if (dotenv.env['GEMINI_API_KEY_$i'] != null)
            dotenv.env['GEMINI_API_KEY_$i']!,
      ],
    ];
    final seen = <String>{};
    final result = <String>[];
    for (final raw in rawSources) {
      for (final part in raw.split(RegExp(r'[\s,;]+'))) {
        final clean = part.trim();
        if (clean.isNotEmpty && seen.add(clean)) {
          result.add(clean);
        }
      }
    }
    return result;
  }

  List<String> _orderedApiKeys(List<String> keys) {
    if (keys.length <= 1) return keys;
    final now = DateTime.now();
    final active = <String>[];
    final cooled = <String>[];
    for (final key in keys) {
      final until = _cooldownUntil[key];
      if (until != null && until.isAfter(now)) {
        cooled.add(key);
      } else {
        active.add(key);
      }
    }
    return [...active, ...cooled];
  }

  /// Menghasilkan [CeritaModel] dari [imageFile].
  Future<CeritaModel> generateStory(File imageFile) async {
    final apiKeys = _resolveApiKeys();
    if (apiKeys.isEmpty) {
      debugPrint('[GeminiStory] GEMINI_API_KEY tidak tersedia; pakai mock.');
      return CeritaModel.mock(imageFile: imageFile);
    }

    if (kIsWeb || imageFile.path.isEmpty || !imageFile.existsSync()) {
      debugPrint('[GeminiStory] File gambar tidak valid/kosong; pakai mock.');
      return CeritaModel.mock(imageFile: imageFile);
    }

    try {
      final bytes = await imageFile.readAsBytes();
      if (bytes.isEmpty) {
        return CeritaModel.mock(imageFile: imageFile);
      }

      final mimeType = _mimeTypeForPath(imageFile.path);
      final encodedPayload = jsonEncode(
        _buildRequestBody(base64Encode(bytes), mimeType),
      );

      for (final apiKey in _orderedApiKeys(apiKeys)) {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
        );

        try {
          final response = await _client
              .post(
                uri,
                headers: const {'Content-Type': 'application/json'},
                body: encodedPayload,
              )
              .timeout(const Duration(seconds: 25));

          if (response.statusCode != 200) {
            debugPrint(
              '[GeminiStory] HTTP ${response.statusCode}: ${response.body}',
            );
            _cooldownUntil[apiKey] = DateTime.now().add(_keyCooldown);
            continue;
          }

          final decoded = jsonDecode(response.body) as Map<String, dynamic>;
          final rawText = _extractTextCandidate(decoded);
          if (rawText == null || rawText.trim().isEmpty) {
            debugPrint('[GeminiStory] Kandidat teks kosong; pakai mock.');
            return CeritaModel.mock(imageFile: imageFile);
          }

          final storyJson = jsonDecode(rawText) as Map<String, dynamic>;
          final cerita = CeritaModel.fromJson(storyJson, imageFile: imageFile);
          if (cerita.scenes.isEmpty) {
            return CeritaModel.mock(imageFile: imageFile);
          }
          _cooldownUntil.remove(apiKey);
          return cerita;
        } catch (error) {
          debugPrint('[GeminiStory] Error key fallback: $error');
          _cooldownUntil[apiKey] = DateTime.now().add(_keyCooldown);
        }
      }
      return CeritaModel.mock(imageFile: imageFile);
    } catch (error) {
      debugPrint('[GeminiStory] Error generateStory: $error; pakai mock.');
      return CeritaModel.mock(imageFile: imageFile);
    }
  }

  String _mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  String? _extractTextCandidate(Map<String, dynamic> payload) {
    final candidates = payload['candidates'];
    if (candidates is! List || candidates.isEmpty) return null;
    final first = candidates.first;
    if (first is! Map) return null;
    final content = first['content'];
    if (content is! Map) return null;
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return null;
    final part = parts.first;
    if (part is! Map) return null;
    return part['text']?.toString();
  }

  Map<String, dynamic> _buildRequestBody(String base64Image, String mimeType) {
    return {
      'systemInstruction': {
        'parts': [
          {
            'text':
                'Kamu adalah pendongeng anak-anak Indonesia yang hangat, '
                'kreatif, dan ramah anak usia 4-9 tahun. Amati gambar anak '
                'yang dikirim, lalu buat cerita pendek berbahasa Indonesia '
                'yang ceria, positif, bebas kekerasan/unsur menakutkan, dan '
                'terdiri dari 2 sampai 3 adegan singkat.',
          },
        ],
      },
      'contents': [
        {
          'parts': [
            {
              'text':
                  'Buat cerita interaktif dari gambar anak ini. Pilih tema '
                  'latar (scene_theme), gerak karakter (motion_type), dan '
                  'efek suara (sfx_type) yang paling cocok dengan objek di '
                  'gambar serta isi tiap adegan.',
            },
            {
              'inline_data': {
                'mime_type': mimeType,
                'data': base64Image,
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.8,
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'required': ['judul', 'pesan_moral', 'scenes'],
          'properties': {
            'judul': {'type': 'STRING'},
            'pesan_moral': {'type': 'STRING'},
            'scenes': {
              'type': 'ARRAY',
              'minItems': 2,
              'maxItems': 3,
              'items': {
                'type': 'OBJECT',
                'required': ['teks', 'scene_theme', 'motion_type', 'sfx_type'],
                'properties': {
                  'teks': {'type': 'STRING'},
                  'scene_theme': {
                    'type': 'STRING',
                    'enum': StorySceneTheme.values
                        .map((e) => e.wireValue)
                        .toList(),
                  },
                  'motion_type': {
                    'type': 'STRING',
                    'enum': StoryMotionType.values
                        .map((e) => e.wireValue)
                        .toList(),
                  },
                  'sfx_type': {
                    'type': 'STRING',
                    'enum': StorySfxType.values
                        .map((e) => e.wireValue)
                        .toList(),
                  },
                },
              },
            },
          },
        },
      },
    };
  }
}
