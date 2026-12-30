import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../../../core/services/sfx_service.dart';
import '../models/cerita_model.dart';

/// Layanan efek suara (SFX) ringan untuk panggung cerita interaktif.
///
/// Menggunakan sintesis WAV in-memory agar tiap [StorySfxType] langsung
/// berbunyi tanpa perlu file aset tambahan dan tetap berjalan offline.
class StorySfxService {
  StorySfxService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  final Map<StorySfxType, Uint8List> _cache = {};

  bool _disposed = false;

  Future<void> play(StorySfxType sfx) async {
    if (_disposed || sfx == StorySfxType.none) return;
    if (!SfxService.instance.enabled) return;
    SfxService.instance.skipTap();
    try {
      final bytes = _cache.putIfAbsent(sfx, () => buildWavBytes(sfx));
      await _player.stop();
      await _player.play(BytesSource(bytes, mimeType: 'audio/wav'));
    } catch (error) {
      // Aman diabaikan pada environment test / platform tanpa audio channel.
      debugPrint('[StorySfx] skip playback ($sfx): $error');
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    try {
      await _player.dispose();
    } catch (_) {}
  }

  /// Menghasilkan byte audio WAV 16-bit mono 22050 Hz untuk [sfx].
  @visibleForTesting
  static Uint8List buildWavBytes(StorySfxType sfx) {
    const sampleRate = 22050;
    final samples = _synthesizeSamples(sfx, sampleRate);
    final dataLength = samples.length * 2;
    final buffer = ByteData(44 + dataLength);

    // RIFF header
    buffer.setUint8(0, 0x52); // R
    buffer.setUint8(1, 0x49); // I
    buffer.setUint8(2, 0x46); // F
    buffer.setUint8(3, 0x46); // F
    buffer.setUint32(4, 36 + dataLength, Endian.little);
    buffer.setUint8(8, 0x57); // W
    buffer.setUint8(9, 0x41); // A
    buffer.setUint8(10, 0x56); // V
    buffer.setUint8(11, 0x45); // E

    // fmt chunk
    buffer.setUint8(12, 0x66); // f
    buffer.setUint8(13, 0x6D); // m
    buffer.setUint8(14, 0x74); // t
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little); // PCM chunk size
    buffer.setUint16(20, 1, Endian.little); // PCM format
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
    buffer.setUint16(32, 2, Endian.little); // Block align
    buffer.setUint16(34, 16, Endian.little); // Bits per sample

    // data chunk
    buffer.setUint8(36, 0x64); // d
    buffer.setUint8(37, 0x61); // a
    buffer.setUint8(38, 0x74); // t
    buffer.setUint8(39, 0x61); // a
    buffer.setUint32(40, dataLength, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      final clamped = samples[i].clamp(-1.0, 1.0);
      buffer.setInt16(44 + i * 2, (clamped * 32767).round(), Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  static List<double> _synthesizeSamples(StorySfxType sfx, int sampleRate) {
    return switch (sfx) {
      StorySfxType.sparkle => _arpeggio(
        [1046.5, 1318.5, 1568.0, 2093.0],
        0.075,
        sampleRate,
      ),
      StorySfxType.boing => _pitchSweep(
        startHz: 240,
        endHz: 640,
        durationSec: 0.28,
        sampleRate: sampleRate,
      ),
      StorySfxType.horn => _doubleTone(
        freqA: 440,
        freqB: 554.37,
        durationSec: 0.26,
        sampleRate: sampleRate,
      ),
      StorySfxType.birds => _arpeggio(
        [1760.0, 2217.5, 1975.5, 2489.0],
        0.06,
        sampleRate,
      ),
      StorySfxType.splash => _pitchSweep(
        startHz: 780,
        endHz: 320,
        durationSec: 0.26,
        sampleRate: sampleRate,
      ),
      StorySfxType.none => const <double>[],
    };
  }

  static List<double> _arpeggio(
    List<double> freqs,
    double noteSec,
    int sampleRate,
  ) {
    final samplesPerNote = (noteSec * sampleRate).round();
    final out = <double>[];
    for (final freq in freqs) {
      for (var i = 0; i < samplesPerNote; i++) {
        final t = i / sampleRate;
        final env = math.sin((i / samplesPerNote) * math.pi);
        out.add(math.sin(2 * math.pi * freq * t) * env * 0.35);
      }
    }
    return out;
  }

  static List<double> _pitchSweep({
    required double startHz,
    required double endHz,
    required double durationSec,
    required int sampleRate,
  }) {
    final count = (durationSec * sampleRate).round();
    final out = <double>[];
    var phase = 0.0;
    for (var i = 0; i < count; i++) {
      final progress = i / count;
      final freq = startHz + (endHz - startHz) * progress;
      phase += (2 * math.pi * freq) / sampleRate;
      final env = math.sin(progress * math.pi);
      out.add(math.sin(phase) * env * 0.35);
    }
    return out;
  }

  static List<double> _doubleTone({
    required double freqA,
    required double freqB,
    required double durationSec,
    required int sampleRate,
  }) {
    final count = (durationSec * sampleRate).round();
    final out = <double>[];
    for (var i = 0; i < count; i++) {
      final t = i / sampleRate;
      final progress = i / count;
      final env = math.sin(progress * math.pi);
      final wave =
          0.5 * math.sin(2 * math.pi * freqA * t) +
          0.5 * math.sin(2 * math.pi * freqB * t);
      out.add(wave * env * 0.35);
    }
    return out;
  }
}
