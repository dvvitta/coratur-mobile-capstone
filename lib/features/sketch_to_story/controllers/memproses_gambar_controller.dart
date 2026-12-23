import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/cerita_model.dart';
import '../repositories/sketch_to_story_repository.dart';
import '../services/gemini_story_service.dart';

/// State fase proses gambar.
enum MemprosesState {
  processing, // sedang berjalan
  done, // selesai
}

/// Controller OOP untuk halaman Memproses Gambar.
///
/// Mengelola animasi progres dan pemanggilan [GeminiStoryService] untuk
/// menghasilkan [CeritaModel] dari gambar anak.
class MemprosesGambarController extends ChangeNotifier {
  MemprosesGambarController({
    required this.imageFile,
    this.repository,
    GeminiStoryService? storyService,
    this.simulationDuration = const Duration(milliseconds: 4200),
  }) : _storyService = storyService ?? GeminiStoryService();

  final File imageFile;
  final SketchToStoryRepository? repository;
  final GeminiStoryService _storyService;
  final Duration simulationDuration;

  // ── State ─────────────────────────────────────────────────────────────────

  MemprosesState _state = MemprosesState.processing;
  double _progress = 0.0; // 0.0 – 1.0
  CeritaModel? _generatedCerita;
  Timer? _ticker;
  bool _disposed = false;

  MemprosesState get state => _state;
  double get progress => _progress;
  bool get isDone => _state == MemprosesState.done;

  /// Pesan status bertahap agar anak tahu proses sedang berjalan.
  String get statusMessage {
    if (_progress >= 0.99 || isDone) {
      return 'Ceritamu sudah siap!';
    }
    if (_progress >= 0.72) {
      return 'Menyiapkan panggung animasi & suara...';
    }
    if (_progress >= 0.35) {
      return 'Merangkai cerita seru dari gambarmu...';
    }
    return 'Mengamati gambarmu dengan cermat...';
  }
  CeritaModel get generatedCerita =>
      _generatedCerita ?? CeritaModel.mock(imageFile: imageFile);

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  /// Mulai progres visual sekaligus generate cerita dari Gemini.
  void start() {
    _startProgressTicker();
    _runGeneration();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    super.dispose();
  }

  // ── Private ───────────────────────────────────────────────────────────────

  void _startProgressTicker() {
    const tickInterval = Duration(milliseconds: 50);
    final totalTicks =
        simulationDuration.inMilliseconds / tickInterval.inMilliseconds;
    _ticker = Timer.periodic(tickInterval, (t) {
      if (_disposed || !hasListeners) {
        t.cancel();
        return;
      }
      // Tahan di 0.92 sampai response Gemini benar-benar siap.
      _progress = (_progress + 1 / totalTicks).clamp(0.0, 0.92);
      notifyListeners();
    });
  }

  Future<void> _runGeneration() async {
    final minDelay = Future<void>.delayed(simulationDuration);
    final storyFuture = repository != null
        ? repository!.generateStory(imageFile)
        : _storyService.generateStory(imageFile);

    final results = await Future.wait<dynamic>([minDelay, storyFuture]);
    if (_disposed) return;

    _generatedCerita = results[1] as CeritaModel;
    _ticker?.cancel();
    _progress = 1.0;
    _state = MemprosesState.done;
    notifyListeners();
  }
}
