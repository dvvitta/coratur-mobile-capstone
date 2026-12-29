import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/responsive/app_layout_mode.dart';
import '../models/susun_gambar_level.dart';
import '../repositories/explore_repository.dart';
import '../widgets/hitung_hewan_layout.dart';
import '../widgets/hitung_hewan_result_popup.dart';
import '../widgets/susun_gambar_board.dart';

/// Permainan puzzle: anak menyeret kepingan gambar ke papan.
class SusunGambarScreen extends StatefulWidget {
  const SusunGambarScreen({
    super.key,
    this.initialLevelIndex = 0,
    this.exploreRepository,
    this.onStageCompleted,
    this.random,
  });

  final int initialLevelIndex;
  final ExploreRepository? exploreRepository;
  final ValueChanged<String>? onStageCompleted;
  final math.Random? random;

  @override
  State<SusunGambarScreen> createState() => _SusunGambarScreenState();
}

class _SusunGambarScreenState extends State<SusunGambarScreen> {
  static const _activityType = 'puzzle';
  static const _completedAnswer = 'selesai';

  final AudioPlayer _backgroundPlayer = AudioPlayer();
  late int _levelIndex = widget.initialLevelIndex.clamp(
    0,
    susunGambarLevels.length - 1,
  );
  late final Future<List<ExploreQuestion>> _remoteQuestions =
      _loadRemoteQuestions();
  Timer? _popupTimer;
  bool _showResultPopup = false;
  String? _hint;

  SusunGambarLevel get _level => susunGambarLevels[_levelIndex];
  bool get _isLastLevel => _levelIndex == susunGambarLevels.length - 1;

  @override
  void initState() {
    super.initState();
    unawaited(_playBackgroundMusic());
    unawaited(_remoteQuestions);
  }

  @override
  void dispose() {
    _popupTimer?.cancel();
    _backgroundPlayer.dispose();
    super.dispose();
  }

  Future<void> _playBackgroundMusic() async {
    try {
      await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);
      await _backgroundPlayer.setVolume(0.30);
      await _backgroundPlayer.play(AssetSource('backsound/sound_jelajah.mp3'));
    } catch (error) {
      debugPrint('[SusunGambar] background music error: $error');
    }
  }

  Future<List<ExploreQuestion>> _loadRemoteQuestions() async {
    try {
      return await widget.exploreRepository?.fetchQuestions(
            activityType: _activityType,
          ) ??
          const [];
    } on Object {
      // Puzzle tetap bisa dimainkan saat offline atau sesi belum aktif.
      return const [];
    }
  }

  Future<void> _submitRemoteAttempt(SusunGambarLevel level) async {
    final questions = await _remoteQuestions;
    // Tanpa soal yang cocok, jangan kirim apa pun agar poin tidak tercatat
    // pada stage lain.
    final question = questions
        .where((q) => q.prompt.toLowerCase().contains(level.animalName))
        .firstOrNull;
    if (question == null) return;
    try {
      await widget.exploreRepository?.submitAttempt(
        questionId: question.id,
        answer: _completedAnswer,
      );
    } on Object {
      // Abaikan error sinkronisasi latar agar pengalaman anak tetap lancar.
    }
  }

  void _onCompleted() {
    widget.onStageCompleted?.call(_level.id);
    unawaited(_submitRemoteAttempt(_level));
    setState(() => _hint = 'Hore, gambarnya jadi!');
    // Beri waktu anak melihat gambar utuhnya dulu.
    _popupTimer?.cancel();
    _popupTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _showResultPopup = true);
    });
  }

  void _onResultAction() {
    if (_isLastLevel) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _levelIndex++;
      _showResultPopup = false;
      _hint = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFFFDDBF),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                resolveAppLayoutMode(constraints.biggest) ==
                AppLayoutMode.phoneLandscape;
            final padding = compact ? 12.0 : 20.0;

            return Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFF6E9), Color(0xFFFFDDBF)],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(padding),
                    child: Column(
                      children: [
                        _buildHeader(compact),
                        SizedBox(height: compact ? 8 : 18),
                        Expanded(
                          child: SusunGambarBoard(
                            key: ValueKey(_level.id),
                            level: _level,
                            random: widget.random,
                            onCompleted: _onCompleted,
                            onPiecePlaced: () =>
                                setState(() => _hint = 'Hebat, pas sekali!'),
                            onWrongDrop: () => setState(
                              () => _hint = 'Coba di tempat lain, ya!',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showResultPopup)
                  HitungHewanResultPopup(
                    layout: HitungHewanDesignLayout(constraints.biggest),
                    isCorrect: true,
                    title: 'Hore, Berhasil!',
                    message: _isLastLevel
                        ? 'Semua puzzle sudah kamu susun!'
                        : 'Kamu berhasil menyusun gambar ${_level.animalName}.',
                    actionLabel: _isLastLevel ? 'Selesai' : null,
                    onAction: _onResultAction,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(bool compact) {
    final buttonSize = compact ? 40.0 : 46.0;
    return Row(
      children: [
        Material(
          color: const Color(0xFF8F6AF7),
          shape: const CircleBorder(),
          child: InkWell(
            key: const Key('susun_gambar_back_button'),
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).maybePop(),
            child: SizedBox.square(
              dimension: buttonSize,
              child: Icon(
                Icons.arrow_back_rounded,
                size: compact ? 21 : 25,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yuk, susun gambar ${_level.animalName}!',
                  key: const Key('susun_gambar_instruction'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 16 : 20,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF4632AB),
                  ),
                ),
                Text(
                  _hint ?? 'Geser kepingan ke tempat yang pas',
                  key: const Key('susun_gambar_hint'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 12 : 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB4480B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
