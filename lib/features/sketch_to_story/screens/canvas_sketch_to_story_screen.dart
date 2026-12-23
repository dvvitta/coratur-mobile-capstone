import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../sketch_challenge/models/sketch_challenge_models.dart';
import '../../sketch_challenge/services/sketch_canvas_exporter.dart';
import '../../sketch_challenge/widgets/instagram_brush_controls.dart';
import '../../sketch_challenge/widgets/instagram_color_bar.dart';
import '../../sketch_challenge/widgets/sketch_canvas_painter.dart';

enum _CanvasToolTray { none, brushes, colors }

typedef CanvasPngExporter =
    Future<File?> Function({
      required List<DrawnLine> lines,
      required Size canvasSize,
    });

/// Halaman kanvas bebas untuk fitur Sketch to Story.
///
/// Menggabungkan bingkai desain Sketch to Story dengan kontrol kuas,
/// slider ketebalan, dan palet warna multi-halaman + spektrum ala Instagram.
/// Pada mode landscape, pemilih kuas, ukuran, dan warna diletakkan di panel
/// kanan di bawah teks agar kanvas gambar lapang.
class CanvasSketchToStoryScreen extends StatefulWidget {
  const CanvasSketchToStoryScreen({
    super.key,
    this.onStoryImageReady,
    this.exporter,
  });

  /// Callback opsional saat gambar PNG berhasil diekspor (untuk testing/override).
  final ValueChanged<File>? onStoryImageReady;

  /// Override opsional untuk mengekspor kanvas ke file PNG.
  final CanvasPngExporter? exporter;

  @override
  State<CanvasSketchToStoryScreen> createState() =>
      _CanvasSketchToStoryScreenState();
}

class _CanvasSketchToStoryScreenState extends State<CanvasSketchToStoryScreen> {
  static const double _minBrushSize = 2.5;
  static const double _maxBrushSize = 26.0;

  Color _selectedColor = InstagramColorBar.colorPages.first[0];
  SketchBrush _selectedBrush = SketchBrush.pencil;
  double _brushSize = 6.0;
  bool _isEraserMode = false;
  _CanvasToolTray _activeTray = _CanvasToolTray.none;

  List<DrawnLine> _lines = [];
  final List<List<DrawnLine>> _undoHistory = [];
  DrawnLine? _activeLine;
  List<DrawnLine>? _erasePreSnapshot;
  bool _eraseDidChange = false;

  Size _canvasSize = Size.zero;
  bool _isExporting = false;

  String get _activeBrushIconAsset {
    if (_selectedBrush == SketchBrush.pencil) {
      return AssetPaths.iconMagicBrush;
    }
    for (final option in storyBrushOptions) {
      if (option.brush == _selectedBrush) return option.iconAsset;
    }
    return AssetPaths.iconMagicBrush;
  }

  void _toggleTray(_CanvasToolTray tray) {
    setState(() {
      if (tray == _CanvasToolTray.brushes && _isEraserMode) {
        _isEraserMode = false;
        _activeTray = _CanvasToolTray.brushes;
        return;
      }
      _activeTray = _activeTray == tray ? _CanvasToolTray.none : tray;
    });
  }

  void _toggleEraser() {
    setState(() {
      _isEraserMode = !_isEraserMode;
      _activeTray = _CanvasToolTray.none;
      _activeLine = null;
    });
  }

  void _selectBrush(StoryBrushOption option) {
    setState(() {
      _selectedBrush = option.brush;
      _brushSize = option.defaultSize;
      _isEraserMode = false;
    });
  }

  void _selectColor(Color color) {
    setState(() {
      _selectedColor = color;
      _isEraserMode = false;
    });
  }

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

  void _handlePointerDown(PointerDownEvent event) {
    if (_activeTray != _CanvasToolTray.none) {
      setState(() => _activeTray = _CanvasToolTray.none);
    }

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
  }

  void _handlePointerMove(PointerMoveEvent event) {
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
      _lines = List<DrawnLine>.from(_lines)..[_lines.length - 1] = _activeLine!;
    });
  }

  void _handlePointerEnd() {
    if (_isEraserMode && _eraseDidChange && _erasePreSnapshot != null) {
      _undoHistory.add(_erasePreSnapshot!);
    }
    _erasePreSnapshot = null;
    _eraseDidChange = false;
    _activeLine = null;
  }

  void _eraseAt(Offset position) {
    final radius = (_brushSize * 1.4).clamp(12.0, 34.0);
    final radiusSq = radius * radius;
    final nextLines = <DrawnLine>[];
    var changed = false;

    for (final line in _lines) {
      var currentSegment = <Offset>[];
      var lineHadErasedPoint = false;

      for (final point in line.points) {
        if ((point - position).distanceSquared <= radiusSq) {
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
      setState(() => _lines = nextLines);
    }
  }

  Future<void> _onCreateStory() async {
    if (_lines.isEmpty || _isExporting) return;
    setState(() => _isExporting = true);

    try {
      final exportFn = widget.exporter ?? SketchCanvasExporter.exportToPngFile;
      final file = await exportFn(
        lines: List<DrawnLine>.from(_lines),
        canvasSize: _canvasSize,
      );
      if (!mounted) return;

      if (file == null) {
        _showMessage('Gagal menyiapkan gambar. Coba gambar lagi ya!');
        return;
      }

      if (widget.onStoryImageReady != null) {
        widget.onStoryImageReady!(file);
        return;
      }

      Navigator.of(context).pushNamed(AppRoutes.memprosesGambar, arguments: file);
    } catch (_) {
      if (mounted) {
        _showMessage('Terjadi kesalahan saat memproses gambar.');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF7C4DFF),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildDrawingCard({required bool externalToolPanel}) {
    return _DrawingBoardCard(
      lines: _lines,
      selectedColor: _selectedColor,
      selectedBrush: _selectedBrush,
      brushSize: _brushSize,
      minBrushSize: _minBrushSize,
      maxBrushSize: _maxBrushSize,
      activeBrushIconAsset: _activeBrushIconAsset,
      isEraserMode: _isEraserMode,
      canUndo: _undoHistory.isNotEmpty,
      activeTray: _activeTray,
      externalToolPanel: externalToolPanel,
      onSizeChanged: (size) => _canvasSize = size,
      onBrushSizeChanged: (size) => setState(() => _brushSize = size),
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerEnd: _handlePointerEnd,
      onBrushTap: () => _toggleTray(_CanvasToolTray.brushes),
      onUndoTap: _undo,
      onEraserTap: _toggleEraser,
      onPaletteTap: () => _toggleTray(_CanvasToolTray.colors),
      onBrushSelected: _selectBrush,
      onColorSelected: _selectColor,
      onClearAllTap: _clearAll,
    );
  }

  Widget _buildSubmitButton({bool compact = false}) {
    return _CreateStoryButton(
      enabled: _lines.isNotEmpty && !_isExporting,
      isLoading: _isExporting,
      compact: compact,
      onTap: _onCreateStory,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFDAD0FF),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: _CanvasBackground(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mode = resolveAppLayoutMode(constraints.biggest);
                final isPhoneLandscape = mode == AppLayoutMode.phoneLandscape;

                if (mode.isLandscape) {
                  final sidebarWidth = isPhoneLandscape ? 286.0 : 330.0;
                  return Padding(
                    padding: isPhoneLandscape
                        ? const EdgeInsets.fromLTRB(18, 6, 18, 10)
                        : const EdgeInsets.fromLTRB(28, 14, 28, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _CanvasHeader(
                          compact: isPhoneLandscape,
                          onBack: () => Navigator.of(context).pop(),
                        ),
                        SizedBox(height: isPhoneLandscape ? 8 : 16),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _buildDrawingCard(
                                  externalToolPanel: true,
                                ),
                              ),
                              SizedBox(width: isPhoneLandscape ? 14 : 22),
                              SizedBox(
                                width: sidebarWidth,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal:
                                                    isPhoneLandscape ? 12 : 16,
                                                vertical:
                                                    isPhoneLandscape ? 9 : 13,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(
                                                  alpha: 0.94,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                                border: Border.all(
                                                  color: const Color(0xFFECE7FF),
                                                ),
                                              ),
                                              child: Text(
                                                'Gambar sesukamu di kanvas, pilih kuas & warna di bawah, lalu buat ceritanya!',
                                                style: TextStyle(
                                                  fontSize:
                                                      isPhoneLandscape ? 11.5 : 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF4C447A),
                                                  height: 1.35,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              height: isPhoneLandscape ? 7 : 12,
                                            ),
                                            InstagramHorizontalBrushSizeBar(
                                              value: _brushSize,
                                              min: _minBrushSize,
                                              max: _maxBrushSize,
                                              activeColor: _selectedColor,
                                              isEraserMode: _isEraserMode,
                                              compact: isPhoneLandscape,
                                              onChanged: (size) => setState(
                                                () => _brushSize = size,
                                              ),
                                            ),
                                            SizedBox(
                                              height: isPhoneLandscape ? 7 : 10,
                                            ),
                                            InstagramBrushPickerTray(
                                              selectedBrush: _selectedBrush,
                                              selectedColor: _selectedColor,
                                              isEraserMode: _isEraserMode,
                                              compact: isPhoneLandscape,
                                              onBrushSelected: _selectBrush,
                                            ),
                                            SizedBox(
                                              height: isPhoneLandscape ? 7 : 10,
                                            ),
                                            InstagramColorBar(
                                              selectedColor: _selectedColor,
                                              compact: isPhoneLandscape,
                                              onColorSelected: _selectColor,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: isPhoneLandscape ? 8 : 14),
                                    _buildSubmitButton(
                                      compact: isPhoneLandscape,
                                    ),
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
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CanvasHeader(
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 18),
                      Expanded(
                        child: _buildDrawingCard(externalToolPanel: false),
                      ),
                      const SizedBox(height: 22),
                      _buildSubmitButton(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Background dekoratif (lingkaran lavender kanan atas + awan lembut di bawah)
// ─────────────────────────────────────────────────────────────────────────────

class _CanvasBackground extends StatelessWidget {
  const _CanvasBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.white),
        Positioned.fill(
          child: IgnorePointer(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                return Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      top: -w * 0.10,
                      right: -w * 0.16,
                      child: Container(
                        width: w * 0.62,
                        height: w * 0.62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFEBE6FF).withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -w * 0.16,
                      right: -w * 0.22,
                      child: Container(
                        width: w * 0.50,
                        height: w * 0.50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFDCD3FF).withValues(alpha: 0.68),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: h * 0.28,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.0),
                              const Color(0xFFE5DDFF).withValues(alpha: 0.55),
                              const Color(0xFFD2C4FF).withValues(alpha: 0.82),
                            ],
                            stops: const [0.0, 0.52, 1.0],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: (h * 0.19).clamp(110.0, 185.0),
                      child: const CustomPaint(painter: _BottomCloudsPainter()),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _BottomCloudsPainter extends CustomPainter {
  const _BottomCloudsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final backCloud = Paint()
      ..color = const Color(0xFFF6F3FF).withValues(alpha: 0.78);
    final frontCloud = Paint()
      ..color = Colors.white.withValues(alpha: 0.72);

    canvas.drawCircle(Offset(w * 0.10, h * 0.66), w * 0.14, backCloud);
    canvas.drawCircle(Offset(w * 0.24, h * 0.58), w * 0.12, backCloud);
    canvas.drawCircle(Offset(w * 0.37, h * 0.74), w * 0.10, backCloud);

    canvas.drawCircle(Offset(w * 0.68, h * 0.64), w * 0.13, backCloud);
    canvas.drawCircle(Offset(w * 0.84, h * 0.56), w * 0.15, backCloud);
    canvas.drawCircle(Offset(w * 0.96, h * 0.70), w * 0.12, backCloud);

    canvas.drawCircle(Offset(w * 0.04, h * 0.92), w * 0.16, frontCloud);
    canvas.drawCircle(Offset(w * 0.21, h * 0.84), w * 0.15, frontCloud);
    canvas.drawCircle(Offset(w * 0.35, h * 0.95), w * 0.11, frontCloud);

    canvas.drawCircle(Offset(w * 0.63, h * 0.92), w * 0.14, frontCloud);
    canvas.drawCircle(Offset(w * 0.79, h * 0.80), w * 0.16, frontCloud);
    canvas.drawCircle(Offset(w * 0.96, h * 0.88), w * 0.14, frontCloud);
  }

  @override
  bool shouldRepaint(covariant _BottomCloudsPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Header: tombol back bulat putih + judul "Sketch to Story"
// ─────────────────────────────────────────────────────────────────────────────

class _CanvasHeader extends StatelessWidget {
  const _CanvasHeader({required this.onBack, this.compact = false});

  final VoidCallback onBack;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 38.0 : 46.0;
    return Row(
      children: [
        Container(
          width: buttonSize,
          height: buttonSize,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6B4DFF).withValues(alpha: 0.14),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              key: const Key('story_canvas_back_button'),
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: Center(
                child: SvgPicture.asset(
                  AssetPaths.iconArrowLeft,
                  width: compact ? 19 : 22,
                  height: compact ? 19 : 22,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF7C4DFF),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            'Sketch to Story',
            style: TextStyle(
              fontSize: compact ? 18 : 21,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF3730A3),
              letterSpacing: -0.3,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Area Kanvas Putih + Toolbar Iconify
// ─────────────────────────────────────────────────────────────────────────────

class _DrawingBoardCard extends StatelessWidget {
  const _DrawingBoardCard({
    required this.lines,
    required this.selectedColor,
    required this.selectedBrush,
    required this.brushSize,
    required this.minBrushSize,
    required this.maxBrushSize,
    required this.activeBrushIconAsset,
    required this.isEraserMode,
    required this.canUndo,
    required this.activeTray,
    required this.externalToolPanel,
    required this.onSizeChanged,
    required this.onBrushSizeChanged,
    required this.onPointerDown,
    required this.onPointerMove,
    required this.onPointerEnd,
    required this.onBrushTap,
    required this.onUndoTap,
    required this.onEraserTap,
    required this.onPaletteTap,
    required this.onBrushSelected,
    required this.onColorSelected,
    required this.onClearAllTap,
  });

  final List<DrawnLine> lines;
  final Color selectedColor;
  final SketchBrush selectedBrush;
  final double brushSize;
  final double minBrushSize;
  final double maxBrushSize;
  final String activeBrushIconAsset;
  final bool isEraserMode;
  final bool canUndo;
  final _CanvasToolTray activeTray;
  final bool externalToolPanel;
  final ValueChanged<Size> onSizeChanged;
  final ValueChanged<double> onBrushSizeChanged;
  final ValueChanged<PointerDownEvent> onPointerDown;
  final ValueChanged<PointerMoveEvent> onPointerMove;
  final VoidCallback onPointerEnd;
  final VoidCallback onBrushTap;
  final VoidCallback onUndoTap;
  final VoidCallback onEraserTap;
  final VoidCallback onPaletteTap;
  final ValueChanged<StoryBrushOption> onBrushSelected;
  final ValueChanged<Color> onColorSelected;
  final VoidCallback onClearAllTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B4DFF).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                onSizeChanged(Size(constraints.maxWidth, constraints.maxHeight));
                return Listener(
                  key: const Key('story_canvas_board'),
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: onPointerDown,
                  onPointerMove: onPointerMove,
                  onPointerUp: (_) => onPointerEnd(),
                  onPointerCancel: (_) => onPointerEnd(),
                  child: CustomPaint(
                    painter: SketchCanvasPainter(lines: lines),
                    size: Size.infinite,
                  ),
                );
              },
            ),

            if (externalToolPanel) ...[
              // Mode landscape: hanya tombol Undo & Eraser ringkas di pojok kanan atas
              // agar anak-anak bebas menggambar di seluruh kanvas.
              Positioned(
                top: 10,
                right: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CompactActionPill(
                      isEraserMode: isEraserMode,
                      canUndo: canUndo,
                      onUndoTap: onUndoTap,
                      onEraserTap: onEraserTap,
                    ),
                    if (isEraserMode && lines.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _ClearAllChip(onTap: onClearAllTap),
                    ],
                  ],
                ),
              ),
            ] else ...[
              // Mode portrait: slider ketebalan vertikal di kiri + pill 4 tombol di atas
              Positioned(
                left: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: InstagramBrushSizeSlider(
                    value: brushSize,
                    min: minBrushSize,
                    max: maxBrushSize,
                    activeColor: selectedColor,
                    isEraserMode: isEraserMode,
                    onChanged: onBrushSizeChanged,
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 12,
                right: 12,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _FloatingToolbarPill(
                      activeBrushIconAsset: activeBrushIconAsset,
                      selectedColor: selectedColor,
                      isEraserMode: isEraserMode,
                      canUndo: canUndo,
                      activeTray: activeTray,
                      onBrushTap: onBrushTap,
                      onUndoTap: onUndoTap,
                      onEraserTap: onEraserTap,
                      onPaletteTap: onPaletteTap,
                    ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: switch (activeTray) {
                        _CanvasToolTray.brushes => InstagramBrushPickerTray(
                          key: const ValueKey('tray_brushes'),
                          selectedBrush: selectedBrush,
                          selectedColor: selectedColor,
                          isEraserMode: isEraserMode,
                          onBrushSelected: onBrushSelected,
                        ),
                        _CanvasToolTray.colors => const SizedBox.shrink(),
                        _CanvasToolTray.none =>
                          isEraserMode && lines.isNotEmpty
                              ? _ClearAllChip(
                                  key: const ValueKey('tray_clear_all'),
                                  onTap: onClearAllTap,
                                )
                              : const SizedBox.shrink(),
                      },
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: activeTray == _CanvasToolTray.colors
                      ? InstagramColorBar(
                          key: const ValueKey('tray_colors'),
                          selectedColor: selectedColor,
                          onColorSelected: onColorSelected,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CompactActionPill extends StatelessWidget {
  const _CompactActionPill({
    required this.isEraserMode,
    required this.canUndo,
    required this.onUndoTap,
    required this.onEraserTap,
  });

  final bool isEraserMode;
  final bool canUndo;
  final VoidCallback onUndoTap;
  final VoidCallback onEraserTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFECE7FF), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToolbarCircleButton(
            key: const Key('story_canvas_undo_button'),
            tooltip: 'Undo',
            size: 34,
            onTap: canUndo ? onUndoTap : null,
            child: SvgPicture.asset(
              AssetPaths.iconUndo,
              width: 18,
              height: 18,
              colorFilter: ColorFilter.mode(
                canUndo ? const Color(0xFF1A1A2E) : const Color(0xFFB3ADC8),
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _ToolbarCircleButton(
            key: const Key('story_canvas_eraser_button'),
            tooltip: 'Penghapus',
            size: 34,
            isSelected: isEraserMode,
            filledPurple: isEraserMode,
            elevated: isEraserMode,
            onTap: onEraserTap,
            child: SvgPicture.asset(
              AssetPaths.iconEraser,
              width: 18,
              height: 18,
              colorFilter: ColorFilter.mode(
                isEraserMode ? Colors.white : const Color(0xFF1A1A2E),
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingToolbarPill extends StatelessWidget {
  const _FloatingToolbarPill({
    required this.activeBrushIconAsset,
    required this.selectedColor,
    required this.isEraserMode,
    required this.canUndo,
    required this.activeTray,
    required this.onBrushTap,
    required this.onUndoTap,
    required this.onEraserTap,
    required this.onPaletteTap,
  });

  final String activeBrushIconAsset;
  final Color selectedColor;
  final bool isEraserMode;
  final bool canUndo;
  final _CanvasToolTray activeTray;
  final VoidCallback onBrushTap;
  final VoidCallback onUndoTap;
  final VoidCallback onEraserTap;
  final VoidCallback onPaletteTap;

  @override
  Widget build(BuildContext context) {
    final brushSelected = !isEraserMode;
    final paletteOpen = activeTray == _CanvasToolTray.colors;
    final brushColor = activeTray == _CanvasToolTray.brushes
        ? const Color(0xFF5B21B6)
        : const Color(0xFF1A1A2E);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFECE7FF), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToolbarCircleButton(
            key: const Key('story_canvas_brush_button'),
            tooltip: 'Pilih Kuas',
            isSelected: brushSelected,
            elevated: brushSelected,
            onTap: onBrushTap,
            child: SvgPicture.asset(
              activeBrushIconAsset,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(brushColor, BlendMode.srcIn),
            ),
          ),
          const SizedBox(width: 12),
          _ToolbarCircleButton(
            key: const Key('story_canvas_undo_button'),
            tooltip: 'Undo',
            onTap: canUndo ? onUndoTap : null,
            child: SvgPicture.asset(
              AssetPaths.iconUndo,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                canUndo ? const Color(0xFF1A1A2E) : const Color(0xFFB3ADC8),
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _ToolbarCircleButton(
            key: const Key('story_canvas_eraser_button'),
            tooltip: 'Penghapus',
            isSelected: isEraserMode,
            filledPurple: isEraserMode,
            elevated: isEraserMode,
            onTap: onEraserTap,
            child: SvgPicture.asset(
              AssetPaths.iconEraser,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                isEraserMode ? Colors.white : const Color(0xFF1A1A2E),
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _ToolbarCircleButton(
            key: const Key('story_canvas_palette_button'),
            tooltip: 'Pilih Warna',
            isSelected: paletteOpen,
            elevated: paletteOpen,
            onTap: onPaletteTap,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                SvgPicture.asset(
                  AssetPaths.iconPalette,
                  width: 22,
                  height: 22,
                ),
                Positioned(
                  right: -3,
                  bottom: -3,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: selectedColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selectedColor == Colors.white
                            ? const Color(0xFFD6CEFA)
                            : Colors.white,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolbarCircleButton extends StatelessWidget {
  const _ToolbarCircleButton({
    super.key,
    required this.tooltip,
    required this.child,
    required this.onTap,
    this.size = 40.0,
    this.isSelected = false,
    this.filledPurple = false,
    this.elevated = false,
  });

  final String tooltip;
  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final bool isSelected;
  final bool filledPurple;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final bgColor = filledPurple
        ? const Color(0xFF7C4DFF)
        : isSelected
        ? const Color(0xFFEDE8FF)
        : const Color(0xFFF3EEFF);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              boxShadow: elevated
                  ? [
                      BoxShadow(
                        color: const Color(0xFF6B4DFF).withValues(alpha: 0.18),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _ClearAllChip extends StatelessWidget {
  const _ClearAllChip({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('story_canvas_clear_all_button'),
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFECE7FF), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.10),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                AssetPaths.iconTrash,
                width: 15,
                height: 15,
                colorFilter: const ColorFilter.mode(
                  Color(0xFFEF4444),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'Hapus Semua',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tombol Utama "Buat Cerita"
// ─────────────────────────────────────────────────────────────────────────────

class _CreateStoryButton extends StatelessWidget {
  const _CreateStoryButton({
    required this.enabled,
    required this.isLoading,
    required this.onTap,
    this.compact = false,
  });

  final bool enabled;
  final bool isLoading;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 44.0 : 54.0;
    final radius = height / 2;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: enabled ? null : const Color(0xFFCBBFF8),
          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF8B5CF6)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF7C4DFF,
              ).withValues(alpha: enabled ? 0.36 : 0.18),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('story_canvas_submit_button'),
            borderRadius: BorderRadius.circular(radius),
            onTap: enabled ? onTap : null,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Buat Cerita',
                      style: TextStyle(
                        fontSize: compact ? 15 : 16.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
