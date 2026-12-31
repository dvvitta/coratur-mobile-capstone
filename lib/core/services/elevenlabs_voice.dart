import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Membuat suara dari teks lewat ElevenLabs, dikunci ke bahasa Indonesia.
///
/// Hasilnya disimpan, jadi kalimat yang sama tidak memakai kuota dua kali.
class ElevenLabsVoice {
  ElevenLabsVoice({
    required this.readEnv,
    http.Client? client,
    this._cacheDirectory,
  }) : _client = client ?? http.Client();

  /// Model pertama paling alami; berikutnya dicoba kalau model itu ditolak.
  /// Keduanya mendukung `language_code`, tidak seperti multilingual_v2.
  static const models = ['eleven_v4', 'eleven_flash_v2_5'];
  static const _maxFiles = 200;
  static const _keyCooldown = Duration(seconds: 60);

  final String? Function(String key) readEnv;
  final http.Client _client;
  final Directory? _cacheDirectory;
  final _pending = <String, Future<Source?>>{};
  final _cooldownUntil = <String, DateTime>{};

  /// Menyiapkan suara lebih awal supaya tidak ada jeda saat diputar.
  void prefetch(String text) {
    if (text.trim().isNotEmpty) unawaited(load(text));
  }

  /// `null` jika belum diatur atau gagal, misalnya kuota habis.
  Future<Source?> load(String text) {
    final value = text.trim();
    final apiKeys = _resolveApiKeys();
    final voiceId = readEnv('ELEVENLABS_VOICE_ID');
    if (value.isEmpty || apiKeys.isEmpty || voiceId == null || voiceId.isEmpty) {
      return Future.value();
    }
    final key = '$voiceId|$value';
    return _pending[key] ??= _load(value, apiKeys, voiceId).whenComplete(() {
      _pending.remove(key);
    });
  }

  Future<Source?> _load(
    String text,
    List<String> apiKeys,
    String voiceId,
  ) async {
    try {
      final file = kIsWeb ? null : _fileFor('$voiceId|$text');
      if (file != null && await file.exists()) {
        return DeviceFileSource(file.path);
      }
      final bytes = await _request(text, apiKeys, voiceId);
      if (bytes == null) return null;
      if (file == null) return BytesSource(bytes, mimeType: 'audio/mpeg');

      await file.parent.create(recursive: true);
      await _removeOldFiles(file.parent);
      // Ganti nama di akhir supaya file setengah jadi tidak pernah diputar.
      final part = File('${file.path}.part');
      await part.writeAsBytes(bytes, flush: true);
      await part.rename(file.path);
      return DeviceFileSource(file.path);
    } catch (error) {
      debugPrint('[TTS] ElevenLabs error=$error');
      return null;
    }
  }

  Future<Uint8List?> _request(
    String text,
    List<String> apiKeys,
    String voiceId,
  ) async {
    for (final apiKey in _orderedApiKeys(apiKeys)) {
      var keyExhausted = false;
      for (final model in models) {
        try {
          final response = await _client
              .post(
                Uri.parse(
                  'https://api.elevenlabs.io/v1/text-to-speech/$voiceId',
                ),
                headers: {
                  'xi-api-key': apiKey,
                  'Content-Type': 'application/json',
                  'Accept': 'audio/mpeg',
                },
                body: jsonEncode({
                  'text': text,
                  'model_id': model,
                  'language_code': 'id',
                  'voice_settings': {
                    'stability': 0.5,
                    'similarity_boost': 0.75,
                    'speed': 0.9,
                  },
                }),
              )
              .timeout(const Duration(seconds: 15));
          if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
            _cooldownUntil.remove(apiKey);
            return response.bodyBytes;
          }
          debugPrint('[TTS] ElevenLabs $model status=${response.statusCode}');
          // Key salah, kuota habis, atau terlalu ramai: coba key cadangan berikutnya.
          if (const {401, 402, 429}.contains(response.statusCode)) {
            _cooldownUntil[apiKey] = DateTime.now().add(_keyCooldown);
            keyExhausted = true;
            break;
          }
        } catch (error) {
          debugPrint('[TTS] ElevenLabs $model request error=$error');
          _cooldownUntil[apiKey] = DateTime.now().add(_keyCooldown);
          break;
        }
      }
      if (!keyExhausted) {
        _cooldownUntil[apiKey] = DateTime.now().add(_keyCooldown);
      }
    }
    return null;
  }

  List<String> _resolveApiKeys() {
    final raw = readEnv('ELEVENLABS_API_KEY');
    if (raw == null || raw.trim().isEmpty) return const [];
    final seen = <String>{};
    final result = <String>[];
    for (final part in raw.split(RegExp(r'[\s,;]+'))) {
      final clean = part.trim();
      if (clean.isNotEmpty && seen.add(clean)) {
        result.add(clean);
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

  File _fileFor(String key) {
    final directory =
        _cacheDirectory ??
        Directory('${Directory.systemTemp.path}/sketchoo_voice');
    final name = [_hash(key, 0x811c9dc5), _hash(key, 0x01234567), key.length];
    return File('${directory.path}/${models.first}_${name.join('_')}.mp3');
  }

  static int _hash(String text, int seed) {
    var hash = seed;
    for (final byte in utf8.encode(text)) {
      hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
    }
    return hash;
  }

  Future<void> _removeOldFiles(Directory directory) async {
    final files = await directory
        .list()
        .where((item) => item is File && item.path.endsWith('.mp3'))
        .cast<File>()
        .toList();
    if (files.length < _maxFiles) return;
    final dated = [for (final file in files) (await file.lastModified(), file)]
      ..sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, file) in dated.take(files.length - _maxFiles ~/ 2)) {
      await file.delete();
    }
  }
}
