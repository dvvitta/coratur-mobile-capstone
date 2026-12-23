import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../../core/services/tts_service.dart';
import '../repositories/explore_repository.dart';
import '../widgets/kenali_huruf_letter_button.dart';
import '../widgets/kenali_huruf_success_popup.dart';
import '../widgets/kenali_huruf_tiger.dart';
import '../widgets/kenali_huruf_white_wave.dart';

class KenaliHurufScreen extends StatefulWidget {
  const KenaliHurufScreen({
    super.key,
    this.visualAnimationTest = false,
    this.exploreRepository,
    this.initialQuestionIndex = 0,
    this.onStageCompleted,
  });

  final bool visualAnimationTest;
  final ExploreRepository? exploreRepository;
  final int initialQuestionIndex;
  final ValueChanged<String>? onStageCompleted;

  @override
  State<KenaliHurufScreen> createState() => _KenaliHurufScreenState();
}

class _KenaliHurufScreenState extends State<KenaliHurufScreen> {
  final _tts = TtsService.instance;
  final AudioPlayer _backgroundPlayer = AudioPlayer();
  bool _musicDuckedForSpeech = false;
  Timer? _timer;
  Timer? _wrongGestureTimer;
  Timer? _wrongResetTimer;
  int _gestureGeneration = 0;
  int _headPose = 0;
  bool _open = false;
  bool _speaking = false;
  int _question = 0;
  bool _showSuccessPopup = false;
  List<ExploreQuestion> _remoteQuestions = const [];
  Future<void>? _questionsLoadFuture;

  final questions = const [
    ('A', 'Apel', 'Ayo pilih huruf A!'),
    ('B', 'Bola', 'Ayo pilih huruf B!'),
    ('C', 'Ceri', 'Ayo pilih huruf C!'),
  ];

  @override
  void initState() {
    super.initState();
    _question = widget.initialQuestionIndex % questions.length;
    _tts.addListener(_onTtsStatusChanged);
    _playBackgroundMusic();
    _questionsLoadFuture = _loadRemoteQuestions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakWithMusicDucked(questions[_question].$3);
    });
  }

  Future<void> _loadRemoteQuestions() async {
    final repo = widget.exploreRepository;
    if (repo == null) return;
    try {
      final questions = await repo.fetchQuestions(
        activityType: 'object_recognition',
      );
      if (!mounted) return;
      _remoteQuestions = questions;
    } on Object {
      // Tetap gunakan soal lokal bila offline atau sesi belum aktif.
    }
  }

  Future<void> _submitRemoteAttempt(String letter, int questionIndex) async {
    final repo = widget.exploreRepository;
    if (repo == null) return;
    if (_remoteQuestions.isEmpty && _questionsLoadFuture != null) {
      await _questionsLoadFuture;
    }
    if (_remoteQuestions.isEmpty) return;

    final wordLower = questions[questionIndex % questions.length].$2.toLowerCase();
    final letterLower = letter.toLowerCase();
    final question = _remoteQuestions.firstWhere(
      (q) =>
          q.prompt.toLowerCase().contains(wordLower) ||
          q.prompt.toLowerCase().contains('huruf $letterLower'),
      orElse: () => _remoteQuestions[questionIndex % _remoteQuestions.length],
    );
    final answerKey = question.options
        .where(
          (opt) =>
              opt.label.trim().toLowerCase() == letterLower ||
              opt.key.trim().toLowerCase() == letterLower,
        )
        .map((opt) => opt.key)
        .firstOrNull;
    try {
      await repo.submitAttempt(
        questionId: question.id,
        answer: answerKey ?? letter,
      );
    } on Object {
      // Abaikan error sinkronisasi latar.
    }
  }

  Future<void> _playBackgroundMusic() async {
    try {
      await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);
      await _backgroundPlayer.setVolume(0.25);
      await _backgroundPlayer.play(AssetSource('backsound/sound_jelajah.mp3'));
    } catch (error) {
      debugPrint('[KenaliHuruf] background music error: $error');
    }
  }

  @override
  void dispose() {
    _tts.removeListener(_onTtsStatusChanged);
    _timer?.cancel();
    _wrongGestureTimer?.cancel();
    _wrongResetTimer?.cancel();
    _backgroundPlayer.dispose();
    _tts.stop();
    super.dispose();
  }

  void _onTtsStatusChanged() {
    if (!mounted) return;
    if (_tts.isSpeaking) {
      if (!_speaking) {
        setState(() {
          _speaking = true;
          _open = true;
        });
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(milliseconds: 180), (_) {
          if (mounted) setState(() => _open = !_open);
        });
      }
    } else if (_speaking || _open) {
      _timer?.cancel();
      setState(() {
        _speaking = false;
        _open = false;
      });
    }
  }

  Future<void> _speakWithMusicDucked(String text) async {
    if (!_musicDuckedForSpeech) {
      _musicDuckedForSpeech = true;
      await _backgroundPlayer.setVolume(0.03);
    }
    await _tts.speak(text);
    _timer?.cancel();
    if (mounted && (_speaking || _open)) {
      setState(() {
        _speaking = false;
        _open = false;
      });
    }
    if (_musicDuckedForSpeech) {
      _musicDuckedForSpeech = false;
      await _backgroundPlayer.setVolume(0.10);
    }
  }

  void _showWrongGesture() {
    _wrongGestureTimer?.cancel();
    _wrongResetTimer?.cancel();
    final generation = ++_gestureGeneration;
    if (!mounted) return;

    setState(() => _headPose = 1);
    _wrongGestureTimer = Timer.periodic(const Duration(milliseconds: 360), (
      timer,
    ) {
      if (!mounted || generation != _gestureGeneration) {
        timer.cancel();
        return;
      }
      setState(() => _headPose = _headPose == 1 ? 2 : 1);
    });
    _wrongResetTimer = Timer(const Duration(milliseconds: 1500), () {
      _wrongGestureTimer?.cancel();
      _wrongGestureTimer = null;
      if (mounted && generation == _gestureGeneration) {
        setState(() => _headPose = 0);
      }
    });
  }

  Future<void> choose(String l) async {
    final correct = l == questions[_question].$1;
    await _tts.stop();
    if (!mounted) return;
    if (correct) {
      final answeredStageId = questions[_question].$1.toLowerCase();
      widget.onStageCompleted?.call(answeredStageId);
      unawaited(_submitRemoteAttempt(l, _question));
      await _speakWithMusicDucked('Bagus sekali! Kamu hebat.');
      if (!mounted) return;
      setState(() {
        _question = (_question + 1) % questions.length;
        _showSuccessPopup = true;
      });
    } else {
      _showWrongGesture();
      await _speakWithMusicDucked('Belum tepat, yuk coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (c, box) {
          final mode = resolveAppLayoutMode(box.biggest);
          if (mode.isLandscape) {
            return _buildLandscape(
              context,
              box.biggest,
              compact: mode == AppLayoutMode.phoneLandscape,
            );
          }

          final s = box.maxWidth / 412;
          final tigerH = box.maxWidth * 1.5;
          final footerH = box.maxWidth * 840 / 1871;
          return Stack(
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                width: box.maxWidth,
                height: footerH,
                child: Image.asset(
                  'assets/images/footerkenali.png',
                  width: box.maxWidth,
                  height: footerH,
                  fit: BoxFit.fill,
                  alignment: Alignment.bottomCenter,
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                width: box.maxWidth,
                height: tigerH,
                child: KenaliHurufTiger(
                  mouthOpen: _speaking && _open,
                  headPose: _headPose,
                  width: box.maxWidth,
                  height: tigerH,
                ),
              ),
              Positioned(
                top: 510 * s,
                left: 0,
                right: 0,
                height: 110 * s,
                child: const KenaliHurufWhiteWave(),
              ),
              Positioned(
                top: 48 * s,
                left: 18 * s,
                width: 58 * s,
                height: 58 * s,
                child: _buildBackButton(s),
              ),
              Positioned(
                top: 57 * s,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Text(
                    'Kenali Huruf',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24 * s,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF4632AB),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 108 * s,
                right: 18 * s,
                child: _buildSpeakButton(s),
              ),
              Positioned(
                top: 570 * s,
                left: 31 * s,
                right: 31 * s,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ['A', 'B', 'C']
                      .map(
                        (l) => KenaliHurufLetterButton(
                          key: Key('kenali_huruf_option_$l'),
                          letter: l,
                          scale: s,
                          onTap: () => choose(l),
                        ),
                      )
                      .toList(),
                ),
              ),
              if (_showSuccessPopup)
                Positioned.fill(
                  child: KenaliHurufSuccessPopup(
                    scale: s,
                    onContinue: () => setState(() => _showSuccessPopup = false),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackButton(double s) {
    return Material(
      color: Colors.transparent,
      child: CircleAvatar(
        backgroundColor: const Color(0xFF8F6AF7),
        child: IconButton(
          key: const Key('kenali_huruf_back'),
          tooltip: 'Kembali ke Jelajah Cilik',
          onPressed: () {
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            } else {
              navigator.pushNamedAndRemoveUntil(
                AppRoutes.jelajahCilik,
                (route) => false,
              );
            }
          },
          icon: Icon(Icons.arrow_back, color: Colors.white, size: 24 * s),
        ),
      ),
    );
  }

  Widget _buildSpeakButton(double s) {
    return GestureDetector(
      key: const Key('kenali_huruf_speak'),
      onTap: () => _speakWithMusicDucked(questions[_question].$3),
      child: Container(
        padding: EdgeInsets.fromLTRB(8 * s, 8 * s, 16 * s, 8 * s),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 12 * s,
              offset: Offset(0, 4 * s),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42 * s,
              height: 42 * s,
              decoration: const BoxDecoration(
                color: Color(0xFF6C42F5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.volume_up_rounded,
                color: Colors.white,
                size: 24 * s,
              ),
            ),
            SizedBox(width: 10 * s),
            Text(
              'Dengarkan\npetunjuknya\nya!',
              style: TextStyle(
                fontSize: 11.5 * s,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1A2E),
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLandscape(
    BuildContext context,
    Size size, {
    required bool compact,
  }) {
    final s = math.min(size.height / 420, size.width / 840).clamp(0.72, 1.35);
    final buttonScale = math.min(
      (size.width * 0.46) / 370,
      (size.height * 0.34) / 120,
    ).clamp(0.68, 1.25);
    final popupScale = math.min(size.width / 412, size.height / 430).clamp(
      0.7,
      1.1,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF6F2FF), Color(0xFFFFFFFF)],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: size.height * 0.22,
          child: Opacity(
            opacity: 0.75,
            child: Image.asset(
              'assets/images/footerkenali.png',
              fit: BoxFit.fill,
              alignment: Alignment.bottomCenter,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 16 : 28,
              vertical: compact ? 10 : 18,
            ),
            child: Row(
              children: [
                // Kolom kiri: Header + Karakter Harimau
                Expanded(
                  flex: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 44 * s,
                            height: 44 * s,
                            child: _buildBackButton(s.clamp(0.8, 1.0)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Kenali Huruf',
                              style: TextStyle(
                                fontSize: (compact ? 20 : 24) * s.clamp(0.85, 1.15),
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF4632AB),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: LayoutBuilder(
                              builder: (context, tigerBox) {
                                final w = math.min(
                                  tigerBox.maxWidth,
                                  tigerBox.maxHeight * (1 / 1.18),
                                );
                                return KenaliHurufTiger(
                                  mouthOpen: _speaking && _open,
                                  headPose: _headPose,
                                  width: w,
                                  height: tigerBox.maxHeight,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: compact ? 14 : 28),
                // Kolom kanan: Petunjuk audio + 3 Kartu Huruf
                Expanded(
                  flex: 11,
                  child: Container(
                    padding: EdgeInsets.all(compact ? 14 : 24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFFE9E2FF),
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1443309A),
                          blurRadius: 18,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: _buildSpeakButton(s.clamp(0.78, 1.05)),
                        ),
                        Column(
                          children: [
                            Text(
                              'Pilih huruf yang tepat!',
                              style: TextStyle(
                                fontSize: compact ? 15 : 18,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF4632AB),
                              ),
                            ),
                            SizedBox(height: compact ? 10 : 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: ['A', 'B', 'C']
                                  .map(
                                    (l) => KenaliHurufLetterButton(
                                      key: Key('kenali_huruf_option_$l'),
                                      letter: l,
                                      scale: buttonScale,
                                      onTap: () => choose(l),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_showSuccessPopup)
          Positioned.fill(
            child: KenaliHurufSuccessPopup(
              scale: popupScale,
              onContinue: () => setState(() => _showSuccessPopup = false),
            ),
          ),
      ],
    );
  }
}
