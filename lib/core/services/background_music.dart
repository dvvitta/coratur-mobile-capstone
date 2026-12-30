import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Musik latar permainan, mengikuti sakelar "Musik" di Profil.
abstract final class BackgroundMusic {
  static const _enabledKey = 'music_enabled';
  static const _asset = 'backsound/sound_jelajah.mp3';

  static bool _enabled = true;
  static bool get enabled => _enabled;

  static Future<void> loadSetting() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_enabledKey) ?? true;
    } catch (error) {
      debugPrint('[Music] load error: $error');
    }
  }

  static Future<void> setEnabled(bool value) async {
    _enabled = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, value);
    } catch (error) {
      debugPrint('[Music] save error: $error');
    }
  }

  /// Memutar musik berulang di [player], kecuali musik dimatikan.
  static Future<void> play(AudioPlayer player, {required double volume}) async {
    if (!_enabled) return;
    try {
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(volume);
      await player.play(AssetSource(_asset));
    } catch (error) {
      debugPrint('[Music] play error: $error');
    }
  }
}
