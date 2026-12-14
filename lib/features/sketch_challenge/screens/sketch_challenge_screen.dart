import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/asset_paths.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../../core/errors/app_failure.dart';
import '../models/sketch_challenge_models.dart';
import '../models/sketch_guide_layout.dart';
import '../repositories/sketch_challenge_complete_repository.dart';
import '../widgets/sketch_drawing_board.dart';
import '../widgets/sketch_header.dart';
import '../widgets/sketch_palette.dart';
import '../widgets/sketch_step_progress.dart';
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
  static const List<Color> _paletteColors = [
    Color(0xFF7C4DFF), // Purple
    Color(0xFFB044F5), // Violet
    Color(0xFFF472B6), // Pink
    Color(0xFFEF4444), // Red
    Color(0xFFF97316), // Orange
    Color(0xFFFACC15), // Yellow
    Color(0xFFA3E635), // Lime
    Color(0xFF34D399), // Mint
    Color(0xFF14B8A6), // Teal
    Color(0xFF22D3EE), // Cyan
    Color(0xFF3B82F6), // Blue
    Color(0xFF2563EB), // Dark blue
    Color(0xFF64748B), // Slate
    Color(0xFF1F2937), // Charcoal
    Color(0xFF92400E), // Brown
    Color(0xFFF9A8D4), // Light pink
    Color(0xFFFDE68A), // Light yellow
    Color(0xFFBBF7D0), // Light green
  ];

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
  Color _selectedColor = _paletteColors[0];
  SketchBrush _selectedBrush = SketchBrush.pencil;
  bool _isEraserMode = false;
  List<DrawnLine> _lines = [];
  DrawnLine? _activeLine;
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
    if (_lines.isNotEmpty) {
      setState(() {
        _lines.removeLast();
      });
    }
  }

  void _toggleEraser() {
    setState(() {
      _isEraserMode = !_isEraserMode;
      _activeLine = null;
    });
  }

  void _eraseAt(Offset position) {
    const eraseRadius = 8.0;
    const eraseRadiusSq = eraseRadius * eraseRadius;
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
              _startedAt = DateTime.now();
            });
          },
          onRetry: () {
            Navigator.of(context).pop();
            setState(() {
              _lines = [];
              _startedAt = DateTime.now();
            });
          },
        ),
      ),
    );
  }

  Widget _buildBoard() {
    return SketchDrawingBoard(
      title: _currentPrompt.title,
      guideAssetPath: _currentPrompt.guideAssetPath,
      guideViewport: _currentPrompt.guideViewport,
      lines: _lines,
      isEraserActive: _isEraserMode,
      onSizeChanged: (size) => _canvasSize = size,
      onPointerDown: (event) {
        if (_isEraserMode) {
          _eraseAt(event.localPosition);
          return;
        }
        setState(() {
          _activeLine = DrawnLine(
            points: [event.localPosition],
            color: _selectedColor,
            strokeWidth: _selectedBrush == SketchBrush.marker
                ? 10.0
                : _selectedBrush == SketchBrush.chalk
                ? 7.0
                : 5.0,
            brush: _selectedBrush,
          );
          _lines.add(_activeLine!);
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
      onPointerUp: (_) => _activeLine = null,
      onPointerCancel: (_) => _activeLine = null,
      onUndo: _undo,
      onClear: _toggleEraser,
    );
  }

  Widget _buildPalette() {
    return SketchPalette(
      colors: _paletteColors,
      selectedColor: _selectedColor,
      onColorSelected: (color) => setState(() {
        _selectedColor = color;
        _isEraserMode = false;
      }),
    );
  }

  Widget _buildBrushes() {
    const brushes = <(SketchBrush, IconData, String)>[
      (SketchBrush.pencil, Icons.edit_rounded, 'Pensil'),
      (SketchBrush.marker, Icons.brush_rounded, 'Spidol'),
      (SketchBrush.neon, Icons.auto_awesome_rounded, 'Neon'),
      (SketchBrush.chalk, Icons.texture_rounded, 'Kapur'),
    ];
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (final (brush, icon, label) in brushes)
            Expanded(
              child: GestureDetector(
                key: ValueKey('sketch_brush_$label'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() {
                  _selectedBrush = brush;
                  _isEraserMode = false;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: brush == _selectedBrush
                        ? const Color(0xFFE8DEFF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: brush == _selectedBrush
                            ? const Color(0xFF5B21B6)
                            : const Color(0xFF8B87A3),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          color: brush == _selectedBrush
                              ? const Color(0xFF5B21B6)
                              : const Color(0xFF8B87A3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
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
        child: const Text(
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
                    ? 280.0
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
                                          _buildBrushes(),
                                          const SizedBox(height: 8),
                                          _buildPalette(),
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
