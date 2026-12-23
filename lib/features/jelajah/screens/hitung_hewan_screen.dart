import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/responsive/app_layout_mode.dart';
import '../models/hitung_hewan_level.dart';
import '../repositories/explore_repository.dart';
import '../widgets/hitung_hewan_layout.dart';
import '../widgets/hitung_hewan_panel.dart';
import '../widgets/hitung_hewan_result_popup.dart';

class HitungHewanScreen extends StatefulWidget {
  const HitungHewanScreen({
    super.key,
    this.level = const HitungHewanLevel(
      id: 'bebek',
      animalName: 'bebek',
      background: 'assets/hitung_hewan/bebek.png',
      correctAnswer: 5,
      options: [4, 5, 6],
    ),
    this.options,
    this.correctAnswer,
    this.exploreRepository,
    this.onStageCompleted,
  });

  final HitungHewanLevel level;
  final List<int>? options;
  final int? correctAnswer;
  final ExploreRepository? exploreRepository;
  final ValueChanged<String>? onStageCompleted;

  @override
  State<HitungHewanScreen> createState() => _HitungHewanScreenState();
}

class _HitungHewanScreenState extends State<HitungHewanScreen>
    with SingleTickerProviderStateMixin {
  int? _selected;
  int? _wrongValue;
  bool _showSuccess = false;
  bool _showResultPopup = false;
  bool _lastAnswerCorrect = false;
  late HitungHewanLevel _currentLevel;
  final AudioPlayer _backgroundPlayer = AudioPlayer();

  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  Timer? _successTimer;
  Timer? _wrongTimer;
  List<ExploreQuestion> _remoteQuestions = const [];
  Future<void>? _questionsLoadFuture;

  @override
  void initState() {
    super.initState();
    _currentLevel = widget.level;
    _playBackgroundMusic();
    _questionsLoadFuture = _loadRemoteQuestions();
  }

  Future<void> _loadRemoteQuestions() async {
    final repo = widget.exploreRepository;
    if (repo == null) return;
    try {
      final questions = await repo.fetchQuestions(activityType: 'counting');
      if (!mounted) return;
      _remoteQuestions = questions;
    } on Object {
      // Tetap gunakan soal lokal bila offline atau sesi belum aktif.
    }
  }

  Future<void> _submitRemoteAttempt(int value) async {
    final repo = widget.exploreRepository;
    if (repo == null) return;
    if (_remoteQuestions.isEmpty && _questionsLoadFuture != null) {
      await _questionsLoadFuture;
    }
    if (_remoteQuestions.isEmpty) return;

    final idx = hitungHewanLevels.indexWhere((l) => l.id == _currentLevel.id);
    final animalLower = _currentLevel.animalName.toLowerCase();
    final question = _remoteQuestions.firstWhere(
      (q) => q.prompt.toLowerCase().contains(animalLower),
      orElse: () =>
          _remoteQuestions[idx >= 0 ? idx % _remoteQuestions.length : 0],
    );
    final answerKey = question.options
        .where(
          (opt) =>
              opt.label.trim() == '$value' || opt.key.trim() == '$value',
        )
        .map((opt) => opt.key)
        .firstOrNull;
    try {
      await repo.submitAttempt(
        questionId: question.id,
        answer: answerKey ?? '$value',
      );
    } on Object {
      // Abaikan error sinkronisasi latar agar pengalaman anak tetap lancar.
    }
  }

  Future<void> _playBackgroundMusic() async {
    try {
      await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);
      await _backgroundPlayer.setVolume(0.30);
      await _backgroundPlayer.play(AssetSource('backsound/sound_jelajah.mp3'));
    } catch (error) {
      debugPrint('[HitungHewan] background music error: $error');
    }
  }

  @override
  void dispose() {
    _successTimer?.cancel();
    _wrongTimer?.cancel();
    _backgroundPlayer.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  List<int> get _options =>
      _currentLevel == widget.level && widget.options != null
          ? widget.options!
          : _currentLevel.options;
  int get _correctAnswer =>
      _currentLevel == widget.level && widget.correctAnswer != null
          ? widget.correctAnswer!
          : _currentLevel.correctAnswer;
  bool get _hasAnsweredCorrectly => _selected == _correctAnswer;

  void _onSelect(int value) {
    if (_hasAnsweredCorrectly) return;

    HapticFeedback.selectionClick();
    setState(() {
      _selected = value;
      _wrongValue = value == _correctAnswer ? null : value;
    });

    if (value == _correctAnswer) {
      widget.onStageCompleted?.call(_currentLevel.id);
      unawaited(_submitRemoteAttempt(value));
      HapticFeedback.mediumImpact();
      _successTimer?.cancel();
      _successTimer = Timer(const Duration(milliseconds: 2600), () {
        if (mounted) setState(() => _showSuccess = false);
      });
      setState(() {
        _showSuccess = true;
        _lastAnswerCorrect = true;
        _showResultPopup = true;
      });
    } else {
      _lastAnswerCorrect = false;
      _showResultPopup = true;
      _shakeController.forward(from: 0);
      _wrongTimer?.cancel();
      _wrongTimer = Timer(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        setState(() {
          _selected = null;
          _wrongValue = null;
        });
      });
    }
  }

  void _goToNextLevel() {
    final index = hitungHewanLevels.indexWhere(
      (level) => level.id == _currentLevel.id,
    );
    final next = index >= 0 && index + 1 < hitungHewanLevels.length
        ? hitungHewanLevels[index + 1]
        : hitungHewanLevels.first;

    _successTimer?.cancel();
    _wrongTimer?.cancel();
    setState(() {
      _currentLevel = next;
      _selected = null;
      _wrongValue = null;
      _showSuccess = false;
      _showResultPopup = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF4FA82E),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
              return const SizedBox.shrink();
            }

            final layout = HitungHewanDesignLayout(
              Size(constraints.maxWidth, constraints.maxHeight),
            );
            final mode = resolveAppLayoutMode(constraints.biggest);
            if (mode.isLandscape) {
              return _buildLandscape(
                layout: layout,
                compact: mode == AppLayoutMode.phoneLandscape,
                constraints: constraints,
              );
            }

            final topHeader = math.max(
              MediaQuery.paddingOf(context).top + 10,
              layout.topOf(50),
            );

            return Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    _currentLevel.background,
                    key: const Key('hitung_hewan_background'),
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                _buildBackButton(layout, topHeader),
                _buildInstruction(layout, topHeader),
                HitungHewanPanel(
                  layout: layout,
                  options: _options,
                  selected: _selected,
                  wrongValue: _wrongValue,
                  shakeController: _shakeController,
                  onSelect: _onSelect,
                ),
                HitungHewanSuccessBanner(
                  layout: layout,
                  showSuccess: _showSuccess,
                ),
                if (_showResultPopup)
                  HitungHewanResultPopup(
                    layout: layout,
                    isCorrect: _lastAnswerCorrect,
                    onAction: () {
                      setState(() {
                        _showResultPopup = false;
                        if (_lastAnswerCorrect) {
                          _goToNextLevel();
                        } else {
                          _selected = null;
                          _wrongValue = null;
                        }
                      });
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBackButton(HitungHewanDesignLayout layout, double top) {
    final size = 46 * layout.scale;

    return Positioned(
      left: 20 * layout.scale,
      top: top,
      width: size,
      height: size,
      child: Material(
        color: const Color(0xFF8F6AF7),
        shape: const CircleBorder(),
        elevation: 0,
        shadowColor: const Color(0x558F6AF7),
        child: InkWell(
          key: const Key('hitung_hewan_back_button'),
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).maybePop(),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x338F6AF7),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 25 * layout.scale,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstruction(HitungHewanDesignLayout layout, double top) {
    return Positioned(
      left: 78 * layout.scale,
      top: top,
      width: layout.size.width - 98 * layout.scale,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: Text(
          'Yuk, hitung ada berapa\n${_currentLevel.animalName} di gambar ini!',
          key: const Key('hitung_hewan_instruction'),
          style: TextStyle(
            fontSize: 20.5 * layout.scale,
            height: 1.22,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF4632AB),
            letterSpacing: -0.3 * layout.scale,
          ),
        ),
      ),
    );
  }

  Widget _buildLandscape({
    required HitungHewanDesignLayout layout,
    required bool compact,
    required BoxConstraints constraints,
  }) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE7F7D4), Color(0xFFCDECB4)],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(compact ? 12 : 22),
            child: Row(
              children: [
                // Kolom kiri: Gambar penuh hewan dengan frame rapi
                Expanded(
                  flex: 11,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x262B5B14),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.asset(
                        _currentLevel.background,
                        key: const Key('hitung_hewan_background'),
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: compact ? 14 : 24),
                // Kolom kanan: Tombol kembali, instruksi, banner sukses, dan tombol angka
                Expanded(
                  flex: 10,
                  child: Container(
                    padding: EdgeInsets.all(compact ? 14 : 22),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFFDFF4C8),
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x182B5B14),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Material(
                              color: const Color(0xFF8F6AF7),
                              shape: const CircleBorder(),
                              child: InkWell(
                                key: const Key('hitung_hewan_back_button'),
                                customBorder: const CircleBorder(),
                                onTap: () => Navigator.of(context).maybePop(),
                                child: SizedBox(
                                  width: compact ? 40 : 46,
                                  height: compact ? 40 : 46,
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
                              child: Text(
                                'Yuk, hitung ada berapa\n${_currentLevel.animalName} di gambar ini!',
                                key: const Key('hitung_hewan_instruction'),
                                style: TextStyle(
                                  fontSize: compact ? 16 : 20,
                                  height: 1.22,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF4632AB),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        HitungHewanSuccessBanner(
                          layout: layout,
                          showSuccess: _showSuccess,
                          inline: true,
                        ),
                        SizedBox(height: compact ? 8 : 12),
                        Center(
                          child: LayoutBuilder(
                            builder: (context, panelBox) => HitungHewanPanel(
                              layout: layout,
                              options: _options,
                              selected: _selected,
                              wrongValue: _wrongValue,
                              shakeController: _shakeController,
                              onSelect: _onSelect,
                              inline: true,
                              maxWidth: math.min(
                                panelBox.maxWidth,
                                compact ? 310 : 380,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_showResultPopup)
          HitungHewanResultPopup(
            layout: layout,
            isCorrect: _lastAnswerCorrect,
            onAction: () {
              setState(() {
                _showResultPopup = false;
                if (_lastAnswerCorrect) {
                  _goToNextLevel();
                } else {
                  _selected = null;
                  _wrongValue = null;
                }
              });
            },
          ),
      ],
    );
  }
}
