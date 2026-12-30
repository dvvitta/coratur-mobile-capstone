import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/asset_paths.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../models/sketch_challenge_models.dart';
import '../models/sketch_guide_layout.dart';
import '../repositories/sketch_challenge_complete_repository.dart';
import '../widgets/instagram_brush_controls.dart';
import '../widgets/instagram_color_bar.dart';
import '../widgets/sketch_drawing_board.dart';
import '../widgets/sketch_header.dart';
import '../widgets/sketch_step_progress.dart';
import '../services/sketch_canvas_exporter.dart';
import 'sketch_challenge_result_screen.dart';

class SketchChallengeScreen extends StatefulWidget {
  const SketchChallengeScreen({
    super.key,
    this.initialScore = 20,
    this.initialPromptId,
    this.completeRepository,
  });

  final int initialScore;
  final String? initialPromptId;
  final SketchChallengeCompleteRepository? completeRepository;

  @override
  State<SketchChallengeScreen> createState() => _SketchChallengeScreenState();
}

class _SketchChallengeScreenState extends State<SketchChallengeScreen> {
  static const double _minBrushSize = 2.5;
  static const double _maxBrushSize = 26.0;

  final List<SketchChallengePrompt> _prompts = const [
    SketchChallengePrompt(
      id: 'bebek',
      title: 'Bebek',
      instruction: 'Ikuti garis putus - putus, gambar\nbebek lucu!',
      stepText: '1/5',
      guideAssetPath: AssetPaths.sketchGuideBebek,
      guideViewport: Rect.fromLTWH(60, 175, 485, 350),
    ),
    SketchChallengePrompt(
      id: 'kucing',
      title: 'Kucing',
      instruction: 'Ikuti garis putus - putus, gambar\nkucing lucu!',
      stepText: '2/5',
      guideAssetPath: AssetPaths.sketchGuideKucing,
      guideViewport: Rect.fromLTWH(150, 95, 350, 517),
    ),
    SketchChallengePrompt(
      id: 'ikan',
      title: 'Ikan',
      instruction: 'Ikuti garis putus - putus, gambar\nikan!',
      stepText: '3/5',
      guideAssetPath: AssetPaths.sketchGuideIkan,
      guideViewport: Rect.fromLTWH(60, 165, 410, 275),
    ),
    SketchChallengePrompt(
      id: 'kupu_kupu',
      title: 'Kupu-Kupu',
      instruction: 'Ikuti garis putus - putus, gambar\nkupu-kupu!',
      stepText: '4/5',
      guideAssetPath: AssetPaths.sketchGuideKupuKupu,
      guideViewport: Rect.fromLTWH(30, 112, 540, 463),
    ),
    SketchChallengePrompt(
      id: 'kura_kura',
      title: 'Kura-Kura',
      instruction: 'Ikuti garis putus - putus, gambar\nkura-kura!',
      stepText: '5/5',
      guideAssetPath: AssetPaths.sketchGuideKuraKura,
      guideViewport: Rect.fromLTWH(40, 185, 521, 320),
    ),
  ];

  late int _currentPromptIndex;
  Color _selectedColor = InstagramColorBar.colorPages.first[0];
  SketchBrush _selectedBrush = SketchBrush.pencil;
  double _brushSize = 5.0;
  bool _isEraserMode = false;
  List<DrawnLine> _lines = [];
  final List<List<DrawnLine>> _undoHistory = [];
  DrawnLine? _activeLine;
  List<DrawnLine>? _erasePreSnapshot;
  bool _eraseDidChange = false;
  bool _submitting = false;
  Size _canvasSize = Size.zero;
  late DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    final targetId = widget.initialPromptId;
    final index = targetId != null
        ? _prompts.indexWhere((p) => p.id == targetId)
        : -1;
    _currentPromptIndex = index >= 0 ? index : 0;
  }

  SketchChallengePrompt get _currentPrompt => _prompts[_currentPromptIndex];

  void _undo() {
    if (_undoHistory.isEmpty) return;
    setState(() {
      _lines = _undoHistory.removeLast();
      _activeLine = null;
    });
  }

  void _clearAll() {
    if (_lines.isEmpty) return;
    setState(() {
      _undoHistory.add(List<DrawnLine>.from(_lines));
      _lines = [];
      _activeLine = null;
    });
  }

  void _toggleEraser() {
    setState(() {
      _isEraserMode = !_isEraserMode;
      _activeLine = null;
    });
  }

  void _eraseAt(Offset position) {
    final eraseRadius = (_brushSize * 1.4).clamp(10.0, 32.0);
    final eraseRadiusSq = eraseRadius * eraseRadius;
    final nextLines = <DrawnLine>[];
    var changed = false;

    for (final line in _lines) {
      var currentSegment = <Offset>[];
      var lineHadErasedPoint = false;

      for (final point in line.points) {
        if ((point - position).distanceSquared <= eraseRadiusSq) {
          lineHadErasedPoint = true;
          changed = true;
          if (currentSegment.length >= 2) {
            nextLines.add(
              DrawnLine(
                points: currentSegment,
                color: line.color,
                strokeWidth: line.strokeWidth,
                brush: line.brush,
              ),
            );
          }
          currentSegment = <Offset>[];
        } else {
          currentSegment.add(point);
        }
      }

      if (!lineHadErasedPoint) {
        nextLines.add(line);
      } else if (currentSegment.length >= 2 ||
          (line.points.length == 1 && currentSegment.isNotEmpty)) {
        nextLines.add(
          DrawnLine(
            points: currentSegment,
            color: line.color,
            strokeWidth: line.strokeWidth,
            brush: line.brush,
          ),
        );
      }
    }

    if (changed) {
      _eraseDidChange = true;
      setState(() {
        _lines = nextLines;
      });
    }
  }

  void _onFinish() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    final prompt = _currentPrompt;
    final lines = List<DrawnLine>.from(_lines);
    final strokeCount = lines.length;
    final totalPoints = lines.fold(0, (sum, l) => sum + l.points.length);
    final durationSeconds = DateTime.now().difference(_startedAt).inSeconds;
    final strokes = SketchGuideLayout(
      boardSize: _canvasSize,
      insets: SketchDrawingBoard.guideInsets(hasSizeSlider: true),
      viewport: prompt.guideViewport,
    ).normalizeLines(lines);

    SketchCompleteResult result;
    try {
      result =
          await (widget.completeRepository?.completeLevel(
                levelId: prompt.id,
                strokeCount: strokeCount,
                totalPoints: totalPoints,
                durationSeconds: durationSeconds,
                strokes: strokes,
              ) ??
              Future.value(
                const SketchCompleteResult(
                  starsEarned: 0,
                  scoreAdded: 0,
                  totalStars: 0,
                  feedbackMessage:
                      'Penilaian gambar belum tersedia. Coba lagi ya!',
                ),
              ));
    } on AppFailure catch (error) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    } catch (_) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hasil gambar belum tersimpan. Coba lagi.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _submitting = false);
    }

    unawaited(_uploadArtwork(result.submissionId, lines));
    if (!mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SketchChallengeResultScreen(
          prompt: prompt,
          lines: lines,
          canvasSize: _canvasSize,
          scoreAdded: result.scoreAdded,
          starsEarned: result.starsEarned,
          feedbackMessage: result.feedbackMessage,
          onNext: () {
            Navigator.of(context).pop();
            setState(() {
              _currentPromptIndex = (_currentPromptIndex + 1) % _prompts.length;
              _lines = [];
              _undoHistory.clear();
              _startedAt = DateTime.now();
            });
          },
          onRetry: () {
            Navigator.of(context).pop();
            setState(() {
              _lines = [];
              _undoHistory.clear();
              _startedAt = DateTime.now();
            });
          },
        ),
      ),
    );
  }

  /// Berjalan di latar; kalau gagal, History memakai gambar panduan level.
  Future<void> _uploadArtwork(
    String? submissionId,
    List<DrawnLine> lines,
  ) async {
    final repository = widget.completeRepository;
    if (repository == null || submissionId == null) return;
    try {
      final png = await SketchCanvasExporter.exportCoverPng(lines);
      if (png == null) return;
      await repository.uploadArtwork(submissionId: submissionId, pngBytes: png);
    } on Object catch (error) {
      debugPrint('[SketchChallenge] artwork upload failed: $error');
    }
  }

  Widget _buildBoard() {
    return SketchDrawingBoard(
      title: _currentPrompt.title,
      guideAssetPath: _currentPrompt.guideAssetPath,
      guideViewport: _currentPrompt.guideViewport,
      lines: _lines,
      isEraserActive: _isEraserMode,
      brushSize: _brushSize,
      minBrushSize: _minBrushSize,
      maxBrushSize: _maxBrushSize,
      selectedColor: _selectedColor,
      onBrushSizeChanged: (size) => setState(() => _brushSize = size),
      onSizeChanged: (size) => _canvasSize = size,
      onPointerDown: (event) {
        if (_isEraserMode) {
          _erasePreSnapshot = List<DrawnLine>.from(_lines);
          _eraseDidChange = false;
          _eraseAt(event.localPosition);
          return;
        }
        setState(() {
          _undoHistory.add(List<DrawnLine>.from(_lines));
          _activeLine = DrawnLine(
            points: [event.localPosition],
            color: _selectedColor,
            strokeWidth: _brushSize,
            brush: _selectedBrush,
          );
          _lines = List<DrawnLine>.from(_lines)..add(_activeLine!);
        });
      },
      onPointerMove: (event) {
        if (_isEraserMode) {
          _eraseAt(event.localPosition);
          return;
        }
        if (_activeLine == null) return;
        setState(() {
          final updatedPoints = List<Offset>.from(_activeLine!.points)
            ..add(event.localPosition);
          _activeLine = DrawnLine(
            points: updatedPoints,
            color: _activeLine!.color,
            strokeWidth: _activeLine!.strokeWidth,
            brush: _activeLine!.brush,
          );
          _lines = List<DrawnLine>.from(_lines)
            ..[_lines.length - 1] = _activeLine!;
        });
      },
      onPointerUp: (_) {
        if (_isEraserMode && _eraseDidChange && _erasePreSnapshot != null) {
          _undoHistory.add(_erasePreSnapshot!);
        }
        _erasePreSnapshot = null;
        _eraseDidChange = false;
        _activeLine = null;
      },
      onPointerCancel: (_) {
        _erasePreSnapshot = null;
        _eraseDidChange = false;
        _activeLine = null;
      },
      onUndo: _undo,
      onClear: _toggleEraser,
      onClearAll: _clearAll,
    );
  }

  Widget _buildPalette({bool compact = false}) {
    return InstagramColorBar(
      compact: compact,
      selectedColor: _selectedColor,
      onColorSelected: (color) => setState(() {
        _selectedColor = color;
        _isEraserMode = false;
      }),
    );
  }

  Widget _buildBrushes({bool compact = false}) {
    return InstagramBrushPickerTray(
      keyPrefix: 'sketch_brush_',
      compact: compact,
      selectedBrush: _selectedBrush,
      selectedColor: _selectedColor,
      isEraserMode: _isEraserMode,
      onBrushSelected: (option) => setState(() {
        _selectedBrush = option.brush;
        _brushSize = option.defaultSize;
        _isEraserMode = false;
      }),
    );
  }

  Widget _buildFinishButton() {
    return SizedBox(
      height: 52,
      child: FilledButton(
        key: const Key('sketch_finish_button'),
        onPressed: _lines.isEmpty || _submitting ? null : _onFinish,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF7C4DFF),
          disabledBackgroundColor: const Color(0xFFD9D2F2),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 0,
        ),
        child: _submitting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: Color(0xFF7C4DFF),
                ),
              )
            : const Text(
                'Selesai',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFF5F6FE),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FE),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final mode = resolveAppLayoutMode(constraints.biggest);
              final isPhoneLandscape = mode == AppLayoutMode.phoneLandscape;
              if (mode.isLandscape) {
                final sidebarWidth = constraints.maxWidth >= Breakpoints.medium
                    ? 340.0
                    : isPhoneLandscape
                    ? 290.0
                    : 300.0;
                return Padding(
                  padding: isPhoneLandscape
                      ? const EdgeInsets.fromLTRB(20, 8, 20, 12)
                      : const EdgeInsets.fromLTRB(28, 12, 28, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SketchHeader(
                        score: widget.initialScore,
                        onBack: () => Navigator.of(context).pop(),
                        singleLine: true,
                      ),
                      SizedBox(height: isPhoneLandscape ? 10 : 16),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _buildBoard()),
                            SizedBox(width: isPhoneLandscape ? 16 : 24),
                            SizedBox(
                              width: sidebarWidth,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(
                                              isPhoneLandscape ? 12 : 18,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF6B4DFF)
                                                      .withValues(alpha: 0.06),
                                                  offset: const Offset(0, 8),
                                                  blurRadius: 20,
                                                ),
                                              ],
                                            ),
                                            child: SketchStepProgress(
                                              instruction:
                                                  _currentPrompt.instruction,
                                              stepText: _currentPrompt.stepText,
                                            ),
                                          ),
                                          SizedBox(
                                            height: isPhoneLandscape ? 10 : 16,
                                          ),
                                          _buildBrushes(
                                            compact: isPhoneLandscape,
                                          ),
                                          const SizedBox(height: 8),
                                          _buildPalette(
                                            compact: isPhoneLandscape,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: isPhoneLandscape ? 10 : 16),
                                  _buildFinishButton(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    SketchHeader(
                      score: widget.initialScore,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 12),
                    SketchStepProgress(
                      instruction: _currentPrompt.instruction,
                      stepText: _currentPrompt.stepText,
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: _buildBoard()),
                    const SizedBox(height: 12),
                    _buildBrushes(),
                    const SizedBox(height: 8),
                    _buildPalette(),
                    const SizedBox(height: 12),
                    _buildFinishButton(),
                    const SizedBox(height: 12),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
