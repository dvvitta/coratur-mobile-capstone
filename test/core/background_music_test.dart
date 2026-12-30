import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sketchoo/core/services/background_music.dart';
import 'package:sketchoo/features/profile/screens/profile_screen.dart';

class _FakePlayer extends Fake implements AudioPlayer {
  int plays = 0;

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {}
  @override
  Future<void> setVolume(double volume) async {}
  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async => plays++;
}

void main() {
  testWidgets('sakelar Musik di Profil mengatur musik dan tersimpan', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await BackgroundMusic.loadSetting();
    final player = _FakePlayer();
    await BackgroundMusic.play(player, volume: 0.3);
    expect(player.plays, 1);

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pump(const Duration(seconds: 1));
    final toggle = find.byKey(const Key('profile_switch_music'));
    await tester.ensureVisible(toggle);
    await tester.pump();
    await tester.tap(toggle);
    await tester.pump(const Duration(seconds: 1));

    await BackgroundMusic.loadSetting();
    expect(BackgroundMusic.enabled, isFalse);
    await BackgroundMusic.play(player, volume: 0.3);
    expect(player.plays, 1);

    await tester.tap(toggle);
    await tester.pump(const Duration(seconds: 1));
    await BackgroundMusic.play(player, volume: 0.3);
    expect(player.plays, 2);
  });
}
