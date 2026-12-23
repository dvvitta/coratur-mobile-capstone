import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;

enum TtsStatus { idle, speaking, stopped, error }

/// Shared TTS engine. One request owns callbacks; stale callbacks are ignored.
class TtsService extends ChangeNotifier {
  TtsService._() {
    _tts.setStartHandler(() {
      debugPrint('[TTS] start request=$_requestId locale=$_locale');
      _setStatus(TtsStatus.speaking);
    });
    _tts.setCompletionHandler(() {
      debugPrint('[TTS] complete request=$_requestId');
      _setStatus(TtsStatus.idle);
    });
    _tts.setCancelHandler(() {
      debugPrint(
        '[TTS] cancel request=$_requestId replacing=$_replacingSpeech',
      );
      if (!_replacingSpeech) _setStatus(TtsStatus.stopped);
    });
    _tts.setErrorHandler((message) {
      debugPrint('[TTS] error request=$_requestId: $message');
      _setStatus(TtsStatus.error);
    });
  }

  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();
  Completer<void>? _audioCompleter;
  TtsStatus _status = TtsStatus.idle;
  String? _locale;
  Map<String, String>? _selectedVoice;
  bool _initialized = false;
  int _requestId = 0;
  bool _replacingSpeech = false;

  TtsStatus get status => _status;
  bool get isSpeaking => _status == TtsStatus.speaking;
  String? get locale => _locale;

  void _setStatus(TtsStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }

  Future<bool> initialize() async {
    if (_initialized) return _locale == 'id-ID';
    try {
      if (kIsWeb) {
        // Browser voice lists often omit locale metadata even when speechSynthesis
        // can speak. Do not reject Web TTS based on getLanguages.
        _locale = 'id-ID';
        debugPrint('[TTS] web platform: use requested locale=$_locale');
      } else {
        final languages = await _tts.getLanguages;
        final available = languages.map((value) => value.toString()).toList();
        _locale = available.cast<String?>().firstWhere(
          (value) => value?.toLowerCase() == 'id-id',
          orElse: () => null,
        );
        debugPrint('[TTS] languages=${available.length} id-ID=$_locale');
        if (_locale == null) {
          _initialized = true;
          _setStatus(TtsStatus.error);
          return false;
        }
      }
      // flutter_tts returns List<dynamic> containing Map<dynamic, dynamic>
      // on Android. Normalize keys and values before passing voice back.
      List<Map<String, String>> voices = const [];
      try {
        if (kIsWeb) {
          debugPrint('[TTS] web platform: skip Android voice enumeration');
        } else {
          final rawVoices = await _tts.getVoices;
          final allVoices = <Map<String, String>>[];
          for (final rawVoice in rawVoices) {
            if (rawVoice is! Map) continue;
            final voice = <String, String>{};
            rawVoice.forEach((key, value) {
              if (key != null && value != null) {
                voice[key.toString()] = value.toString();
              }
            });
            if (voice.isNotEmpty) allVoices.add(voice);
          }
          debugPrint('[TTS] all voices=$allVoices');
          voices = allVoices.where((voice) {
            final language = (voice['locale'] ?? voice['language'] ?? '')
                .toLowerCase()
                .replaceAll('_', '-');
            return language == 'id-id' || language.startsWith('id-');
          }).toList();
          debugPrint('[TTS] Indonesian voices=$voices');
        }
      } catch (error) {
        debugPrint('[TTS] voice list unavailable: $error; using default voice');
      }

      if (kIsWeb) {
        debugPrint('[TTS] web platform: use browser default voice');
      } else if (voices.isEmpty) {
        debugPrint('[TTS] no Indonesian voice found; using engine default');
      } else {
        final network = voices.where((voice) {
          final name = '${voice['name']} ${voice['variant']}'.toLowerCase();
          return name.contains('network');
        }).toList();
        final local = voices.where((voice) {
          final name = '${voice['name']} ${voice['variant']}'.toLowerCase();
          return name.contains('local');
        }).toList();
        final candidates = network.isNotEmpty
            ? network
            : (local.isNotEmpty ? local : voices);
        _selectedVoice = candidates.first;
        final voiceResult = await _tts.setVoice(_selectedVoice!);
        final kind = network.isNotEmpty
            ? 'network'
            : (local.isNotEmpty ? 'local' : 'available');
        debugPrint(
          '[TTS] selected $kind voice=$_selectedVoice result=$voiceResult',
        );
      }

      final languageResult = await _tts.setLanguage(_locale!);
      final rateResult = await _tts.setSpeechRate(0.49);
      final pitchResult = await _tts.setPitch(1.0);
      final volumeResult = await _tts.setVolume(1.0);
      final completionResult = await _tts.awaitSpeakCompletion(true);
      debugPrint(
        '[TTS] configured language=$languageResult rate=$rateResult '
        'pitch=$pitchResult volume=$volumeResult '
        'awaitCompletion=$completionResult',
      );
      _initialized = true;
      _setStatus(TtsStatus.idle);
      return true;
    } catch (error) {
      debugPrint('[TTS] initialize error: $error');
      _initialized = true;
      _setStatus(TtsStatus.error);
      return false;
    }
  }

  Future<bool> speakWithVoiceSettings(
    String text,
    String voiceId, {
    double pitch = 1.0,
    double speechRate = 0.49,
  }) async {
    final value = text.trim();
    if (value.isEmpty) {
      debugPrint('[TTS] sample skipped: empty text voice=$voiceId');
      return false;
    }
    final request = ++_requestId;
    debugPrint(
      '[TTS] sample voice=$voiceId locale=id-ID rate=$speechRate pitch=$pitch '
      'request=$request text="$value"',
    );
    try {
      final ready = await initialize();
      if (!ready || request != _requestId) {
        debugPrint('[TTS] sample aborted voice=$voiceId ready=$ready');
        return false;
      }
      final result = await _tts.setVoice(<String, String>{
        'name': voiceId,
        'locale': 'id-ID',
      });
      debugPrint('[TTS] sample setVoice voice=$voiceId result=$result');
      await _tts.setLanguage('id-ID');
      await _tts.setSpeechRate(speechRate);
      await _tts.setPitch(pitch);
      await _tts.stop();
      if (request != _requestId) return false;
      final speakResult = await _tts.speak(value);
      debugPrint('[TTS] sample speak voice=$voiceId result=$speakResult');
      return speakResult == 1 || speakResult == true || speakResult == null;
    } catch (error) {
      debugPrint('[TTS] sample error voice=$voiceId error=$error');
      if (request == _requestId) _setStatus(TtsStatus.error);
      return false;
    }
  }

  Future<bool> speakWithVoice(String text, String voiceId) async {
    return speakWithVoiceSettings(text, voiceId);
  }

  /* legacy implementation removed */
  /*
    final value = text.trim();
    if (value.isEmpty) {
      debugPrint('[TTS] sample skipped: empty text voice=$voiceId');
      return false;
    }
    final request = ++_requestId;
    debugPrint(
      '[TTS] sample voice=$voiceId locale=id-ID rate=0.49 pitch=1.0 '
      'request=$request text="$value"',
    );
    try {
      final ready = await initialize();
      if (!ready || request != _requestId) {
        debugPrint('[TTS] sample aborted voice=$voiceId ready=$ready');
        return false;
      }
      final result = await _tts.setVoice(<String, String>{
        'name': voiceId,
        'locale': 'id-ID',
      });
      debugPrint('[TTS] sample setVoice voice=$voiceId result=$result');
      await _tts.setLanguage('id-ID');
      await _tts.setSpeechRate(0.49);
      await _tts.setPitch(1.0);
      await _tts.stop();
      if (request != _requestId) return false;
      final speakResult = await _tts.speak(value);
      debugPrint('[TTS] sample speak voice=$voiceId result=$speakResult');
      return speakResult == 1 || speakResult == true || speakResult == null;
    } catch (error) {
      debugPrint('[TTS] sample error voice=$voiceId error=$error');
      if (request == _requestId) _setStatus(TtsStatus.error);
      return false;
    }
  }
  */

  String? _readEnv(String key) {
    if (!dotenv.isInitialized) return null;
    final value = dotenv.env[key]?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> _stopAudioPlayer() async {
    final completer = _audioCompleter;
    _audioCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
    try {
      await _audioPlayer.stop();
    } catch (error) {
      debugPrint('[TTS] audioPlayer stop error: $error');
    }
  }

  /// Returns `true` if spoken via ElevenLabs, `false` if aborted/cancelled,
  /// or `null` if unconfigured/failed so caller can fall back to `flutter_tts`.
  Future<bool?> _speakWithElevenLabs(String text, int request) async {
    final apiKey = _readEnv('ELEVENLABS_API_KEY');
    final voiceId = _readEnv('ELEVENLABS_VOICE_ID');
    if (apiKey == null || voiceId == null) return null;

    try {
      final uri = Uri.parse(
        'https://api.elevenlabs.io/v1/text-to-speech/$voiceId',
      );
      final response = await http.post(
        uri,
        headers: {
          'xi-api-key': apiKey,
          'Content-Type': 'application/json',
          'Accept': 'audio/mpeg',
        },
        body: jsonEncode({
          'text': text,
          'model_id': 'eleven_multilingual_v2',
          'voice_settings': {
            'stability': 0.5,
            'similarity_boost': 0.75,
            'style': 0.0,
            'speed': 0.9,
            'use_speaker_boost': true,
          },
        }),
      );
      if (request != _requestId) return false;
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        debugPrint(
          '[TTS] ElevenLabs failed status=${response.statusCode}; '
          'falling back to flutter_tts',
        );
        return null;
      }

      await _stopAudioPlayer();
      if (request != _requestId) return false;

      final completer = Completer<void>();
      _audioCompleter = completer;
      StreamSubscription<void>? sub;
      sub = _audioPlayer.onPlayerComplete.listen((_) {
        if (!completer.isCompleted) completer.complete();
      });

      File? tempFile;
      try {
        final Source source;
        if (kIsWeb) {
          source = BytesSource(response.bodyBytes, mimeType: 'audio/mpeg');
        } else {
          tempFile = File(
            '${Directory.systemTemp.path}/elevenlabs_tts_$request.mp3',
          );
          await tempFile.writeAsBytes(response.bodyBytes, flush: true);
          if (request != _requestId) return false;
          source = DeviceFileSource(tempFile.path);
        }
        await _audioPlayer.play(source);
        if (request != _requestId) return false;
        _setStatus(TtsStatus.speaking);
        await completer.future;
      } finally {
        await sub.cancel();
        if (tempFile != null && await tempFile.exists()) {
          unawaited(tempFile.delete().catchError((_) => tempFile!));
        }
      }

      if (_audioCompleter == completer) {
        _audioCompleter = null;
      }
      if (request == _requestId && _status == TtsStatus.speaking) {
        _setStatus(TtsStatus.idle);
      }
      return true;
    } catch (error) {
      debugPrint(
        '[TTS] ElevenLabs error=$error; falling back to flutter_tts',
      );
      return null;
    }
  }

  Future<bool> speak(String text) async {
    final value = text.trim();
    if (value.isEmpty) {
      debugPrint('[TTS] speak skipped: empty text');
      return false;
    }
    final request = ++_requestId;
    debugPrint('[TTS] speak request=$request text="$value"');

    await _stopAudioPlayer();
    final elevenResult = await _speakWithElevenLabs(value, request);
    if (elevenResult != null) return elevenResult;
    if (request != _requestId) return false;

    final ready = await initialize();
    debugPrint('[TTS] initialize result=$ready request=$request');
    if (!ready || request != _requestId) {
      debugPrint(
        '[TTS] speak aborted request=$request ready=$ready current=$_requestId',
      );
      return false;
    }
    try {
      _replacingSpeech = true;
      await _tts.stop();
      _replacingSpeech = false;
      if (request != _requestId) return false;
      final result = await _tts.speak(value);
      debugPrint('[TTS] speak result=$result request=$request');
      return result == 1 || result == true || result == null;
    } catch (error) {
      debugPrint('[TTS] speak error request=$request: $error');
      if (request == _requestId) _setStatus(TtsStatus.error);
      return false;
    }
  }

  Future<void> stop() async {
    final request = ++_requestId;
    debugPrint('[TTS] stop request=$request');
    await _stopAudioPlayer();
    try {
      await _tts.stop();
    } catch (error) {
      debugPrint('[TTS] stop error: $error');
    }
    _replacingSpeech = false;
    _setStatus(TtsStatus.stopped);
  }
}
