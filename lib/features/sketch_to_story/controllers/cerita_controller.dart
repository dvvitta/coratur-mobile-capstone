import 'package:flutter/foundation.dart';

import '../models/cerita_model.dart';

/// State pemutaran TTS.
enum TtsState { stopped, playing, paused }

/// Controller OOP untuk halaman Cerita Sketch to Story.
///
/// Mengelola state TTS (Text-to-Speech), adegan aktif, dan data cerita.
/// Tidak menyentuh UI — emit perubahan via [ChangeNotifier].
class CeritaController extends ChangeNotifier {
  CeritaController({required this.cerita});

  final CeritaModel cerita;

  // ── State ─────────────────────────────────────────────────────────────────

  TtsState _ttsState = TtsState.stopped;
  int _activeSceneIndex = 0;
  bool _isSfxMuted = false;

  TtsState get ttsState => _ttsState;
  bool get isPlaying => _ttsState == TtsState.playing;
  int get activeSceneIndex => _activeSceneIndex;
  bool get isSfxMuted => _isSfxMuted;

  StoryScene get activeScene {
    if (cerita.scenes.isEmpty) {
      return const StoryScene(teks: '');
    }
    final safeIndex = _activeSceneIndex.clamp(0, cerita.scenes.length - 1);
    return cerita.scenes[safeIndex];
  }

  // Callback ke screen — butuh plugin TTS / audio player aktual.
  VoidCallback? onStartTts;
  VoidCallback? onStopTts;
  ValueChanged<StorySfxType>? onPlaySfx;

  // ── Actions ───────────────────────────────────────────────────────────────

  void toggleSfxMute() {
    _isSfxMuted = !_isSfxMuted;
    notifyListeners();
  }

  /// Memainkan SFX reaksi saat anak mengetuk karakter di panggung cerita.
  void tappedCharacter() {
    if (_isSfxMuted) return;
    final sfx = activeScene.sfxType == StorySfxType.none
        ? StorySfxType.sparkle
        : activeScene.sfxType;
    onPlaySfx?.call(sfx);
  }

  /// Benda di panggung diketuk.
  void tappedProp() {
    if (!_isSfxMuted) onPlaySfx?.call(StorySfxType.boing);
  }

  /// Mengganti adegan aktif (dari progres TTS atau ketukan user pada paragraf).
  void selectScene(int index, {bool playSfx = true}) {
    if (cerita.scenes.isEmpty) return;
    final safeIndex = index.clamp(0, cerita.scenes.length - 1);
    if (_activeSceneIndex == safeIndex) return;
    _activeSceneIndex = safeIndex;
    notifyListeners();
    if (playSfx && !_isSfxMuted && activeScene.sfxType != StorySfxType.none) {
      onPlaySfx?.call(activeScene.sfxType);
    }
  }

  /// Tombol "Mulai Sekarang" ditekan.
  void tappedMulaiSekarang() {
    if (_ttsState == TtsState.playing) {
      _ttsState = TtsState.stopped;
      notifyListeners();
      onStopTts?.call();
    } else {
      _ttsState = TtsState.playing;
      notifyListeners();
      onStartTts?.call();
    }
  }

  /// Dipanggil dari screen ketika TTS selesai diputar.
  void onTtsCompleted() {
    _ttsState = TtsState.stopped;
    notifyListeners();
  }

  // ── Teks yang dibacakan TTS ───────────────────────────────────────────────

  /// Gabungan seluruh teks cerita untuk diumpan ke TTS engine.
  String get fullTtsText {
    final buffer = StringBuffer()
      ..writeln(cerita.judul)
      ..writeln();
    for (final p in cerita.paragraf) {
      buffer
        ..writeln(p)
        ..writeln();
    }
    buffer.write('Pesan moral: ${cerita.pesanMoral}');
    return buffer.toString();
  }
}
