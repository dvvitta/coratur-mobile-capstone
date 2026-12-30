import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Efek suara aplikasi. Filenya dibuat oleh `tool/generate_sfx.py`.
enum Sfx {
  /// Semua tombol dan kartu; diputar otomatis oleh `TapSoundScope`.
  tap('tap'),

  /// Level atau hadiah yang masih terkunci.
  locked('locked'),

  /// Kepingan puzzle diangkat dan terpasang.
  pick('pick'),
  snap('snap'),

  wrong('wrong'),
  correct('correct'),

  /// Satu permainan atau cerita selesai.
  success('success', isFanfare: true),
  star1('star_1', isFanfare: true),
  star2('star_2', isFanfare: true),
  star3('star_3', isFanfare: true),
  mission('mission', isFanfare: true),
  badge('badge', isFanfare: true);

  const Sfx(this._file, {this.isFanfare = false});

  final String _file;

  /// Fanfare tidak saling bertumpuk: yang baru menghentikan yang lama.
  final bool isFanfare;

  String get asset => 'sfx/$_file.wav';

  static Sfx forStars(int stars) => switch (stars) {
    <= 0 => wrong,
    1 => star1,
    2 => star2,
    _ => star3,
  };
}

/// Pemutar suara di belakang [SfxService]; diganti pada pengujian.
abstract interface class SfxOutput {
  Future<void> load();
  Future<void> play(Sfx sfx);
  Future<void> stop(Sfx sfx);
}

class SfxService extends ChangeNotifier {
  SfxService({SfxOutput? output}) : _output = output ?? _PlayerSfxOutput();

  /// Bisa diganti pada pengujian.
  static SfxService instance = SfxService();

  static const _enabledKey = 'sfx_enabled';

  final SfxOutput _output;
  bool _enabled = true;
  bool _ready = false;
  int _playCount = 0;
  Sfx? _lastFanfare;

  bool get enabled => _enabled;

  /// Memuat pengaturan dan semua suara. Sebelum selesai, aplikasi tetap jalan
  /// tanpa suara.
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_enabledKey) ?? true;
      notifyListeners();
      await _output.load();
      _ready = true;
    } catch (error) {
      debugPrint('[Sfx] init error: $error');
    }
  }

  Future<void> setEnabled(bool value) async {
    if (_enabled == value) return;
    _enabled = value;
    if (!value) _stopFanfare();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, value);
    } catch (error) {
      debugPrint('[Sfx] save error: $error');
    }
  }

  void play(Sfx sfx) {
    _playCount++;
    if (!_enabled || !_ready) return;
    if (sfx.isFanfare) {
      _stopFanfare();
      _lastFanfare = sfx;
    }
    unawaited(_guard(_output.play(sfx)));
  }

  /// Memutar suara klik setelah handler tombol selesai, kecuali handler itu
  /// sudah memutar suaranya sendiri (misalnya jawaban benar).
  void playTap() {
    final before = _playCount;
    scheduleMicrotask(() {
      if (_playCount == before) play(Sfx.tap);
    });
  }

  /// Dipanggil handler yang bunyinya berasal dari pemutar lain.
  void skipTap() => _playCount++;

  void _stopFanfare() {
    final last = _lastFanfare;
    _lastFanfare = null;
    if (last != null) unawaited(_guard(_output.stop(last)));
  }

  Future<void> _guard(Future<void> action) async {
    try {
      await action;
    } catch (error) {
      debugPrint('[Sfx] playback error: $error');
    }
  }
}

class _PlayerSfxOutput implements SfxOutput {
  final Map<Sfx, AudioPlayer> _players = {};

  @override
  Future<void> load() async {
    // Tanpa ini Android menghentikan musik latar setiap ada efek suara, dan
    // iOS menghentikan musik dari aplikasi lain.
    final context = AudioContext(
      android: const AudioContextAndroid(
        audioFocus: AndroidAudioFocus.none,
        usageType: AndroidUsageType.game,
        contentType: AndroidContentType.sonification,
      ),
      iOS: AudioContextIOS(
        options: const {AVAudioSessionOptions.mixWithOthers},
      ),
    );
    final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    // iOS hanya mengenal satu pengaturan untuk seluruh aplikasi.
    if (isIOS) await AudioPlayer.global.setAudioContext(context);

    await Future.wait(
      Sfx.values.map((sfx) async {
        final player = AudioPlayer();
        // Harus stop, bukan release, agar suara tetap siap diputar ulang.
        await player.setReleaseMode(ReleaseMode.stop);
        if (isAndroid) {
          await player.setAudioContext(context);
          await player.setPlayerMode(PlayerMode.lowLatency);
        }
        await player.setSource(AssetSource(sfx.asset));
        _players[sfx] = player;
      }),
    );
  }

  @override
  Future<void> play(Sfx sfx) async {
    final player = _players[sfx];
    if (player == null) return;
    await player.stop();
    await player.resume();
  }

  @override
  Future<void> stop(Sfx sfx) async => _players[sfx]?.stop();
}
