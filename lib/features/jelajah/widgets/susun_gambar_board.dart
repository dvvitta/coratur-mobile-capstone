import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/services/sfx_service.dart';
import '../../../core/widgets/success_celebration.dart';
import '../models/susun_gambar_level.dart';

/// Papan puzzle beserta tempat kepingan. Kepingan yang dilepas di dekat
/// posisinya menempel otomatis; selain itu meluncur kembali ke tempatnya.
class SusunGambarBoard extends StatefulWidget {
  const SusunGambarBoard({
    super.key,
    required this.level,
    required this.onCompleted,
    this.onWrongDrop,
    this.onPiecePlaced,
    this.random,
  });

  final SusunGambarLevel level;
  final VoidCallback onCompleted;
  final VoidCallback? onWrongDrop;
  final VoidCallback? onPiecePlaced;

  /// Bisa diisi agar urutan kepingan tetap saat pengujian.
  final math.Random? random;

  @override
  State<SusunGambarBoard> createState() => _SusunGambarBoardState();
}

class _SusunGambarBoardState extends State<SusunGambarBoard> {
  /// Kepingan pada tiap slot tempat kepingan.
  late final List<int> _slots;

  /// Urutan gambar; kepingan yang terakhir dipegang berada paling atas.
  late final List<int> _paintOrder;
  final Set<int> _placed = {};

  /// Kepingan yang terakhir terpasang; tempatnya diberi percikan bintang.
  int? _lastPlaced;

  /// Titik tengah tiap kepingan yang sedang diseret (bisa beberapa jari).
  final Map<int, Offset> _dragCenters = {};

  @override
  void initState() {
    super.initState();
    _slots = List.generate(widget.level.pieceCount, (i) => i)
      ..shuffle(widget.random);
    _paintOrder = List.of(_slots);
  }

  void _startDrag(int piece, Offset center) {
    if (_placed.contains(piece)) return;
    HapticFeedback.selectionClick();
    SfxService.instance.play(Sfx.pick);
    setState(() {
      _dragCenters[piece] = center;
      _paintOrder
        ..remove(piece)
        ..add(piece);
    });
  }

  void _updateDrag(int piece, Offset delta, Size area) {
    final center = _dragCenters[piece];
    if (center == null) return;
    final next = center + delta;
    setState(() {
      _dragCenters[piece] = Offset(
        next.dx.clamp(0, area.width),
        next.dy.clamp(0, area.height),
      );
    });
  }

  void _endDrag(int piece, _BoardGeometry geometry) {
    final center = _dragCenters[piece];
    if (center == null) return;
    final target = geometry.cellRect(piece);
    final isCorrect =
        (center - target.center).distance <= target.longestSide * 0.6;

    setState(() {
      _dragCenters.remove(piece);
      if (isCorrect) {
        _placed.add(piece);
        _lastPlaced = piece;
        // Kepingan yang sudah menempel tidak boleh menutupi yang lain.
        _paintOrder
          ..remove(piece)
          ..insert(0, piece);
      }
    });

    if (isCorrect) {
      HapticFeedback.mediumImpact();
      SfxService.instance.play(Sfx.snap);
      if (_placed.length == widget.level.pieceCount) {
        widget.onCompleted();
      } else {
        widget.onPiecePlaced?.call();
      }
    } else if (geometry.board.contains(center)) {
      SfxService.instance.play(Sfx.wrong);
      widget.onWrongDrop?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final geometry = _BoardGeometry(constraints.biggest, widget.level);
        final completed = _placed.length == widget.level.pieceCount;

        return Stack(
          children: [
            Positioned.fromRect(
              rect: geometry.tray,
              child: DecoratedBox(
                key: const Key('susun_gambar_tray'),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: geometry.board.inflate(_BoardGeometry.frame),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33E8590C),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),
            Positioned.fromRect(
              rect: geometry.board,
              child: ClipRRect(
                key: const Key('susun_gambar_board'),
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Bayangan gambar sebagai petunjuk letak kepingan.
                    Opacity(
                      opacity: 0.22,
                      child: Image.asset(widget.level.image, fit: BoxFit.fill),
                    ),
                    CustomPaint(
                      painter: _GridPainter(
                        rows: widget.level.rows,
                        columns: widget.level.columns,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (final piece in _paintOrder)
              _buildPiece(piece, geometry, constraints.biggest),
            if (completed)
              Positioned.fromRect(
                rect: geometry.board,
                child: IgnorePointer(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 450),
                    builder: (context, value, child) =>
                        Opacity(opacity: value, child: child),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(widget.level.image, fit: BoxFit.fill),
                    ),
                  ),
                ),
              ),
            if (_lastPlaced case final piece?)
              Positioned.fromRect(
                key: ValueKey('susun_gambar_sparkle_$piece'),
                rect: Rect.fromCircle(
                  center: geometry.cellRect(piece).center,
                  radius: geometry.cellRect(piece).longestSide,
                ),
                child: const SuccessSparkle(),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPiece(int piece, _BoardGeometry geometry, Size area) {
    final placed = _placed.contains(piece);
    final dragCenter = _dragCenters[piece];
    final cell = geometry.cellRect(piece);
    final home = geometry.slotRect(_slots.indexOf(piece));
    final Rect rect;
    if (dragCenter != null) {
      rect = Rect.fromCenter(
        center: dragCenter,
        width: cell.width,
        height: cell.height,
      );
    } else {
      rect = placed ? cell : home;
    }

    return AnimatedPositioned.fromRect(
      key: ValueKey('susun_gambar_piece_$piece'),
      rect: rect,
      duration: dragCenter != null
          ? Duration.zero
          : Duration(milliseconds: placed ? 160 : 380),
      curve: Curves.easeOutCubic,
      child: IgnorePointer(
        ignoring: placed,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (_) => _startDrag(piece, home.center),
          onPanUpdate: (details) => _updateDrag(piece, details.delta, area),
          onPanEnd: (_) => _endDrag(piece, geometry),
          onPanCancel: () {
            if (_dragCenters.containsKey(piece)) {
              setState(() => _dragCenters.remove(piece));
            }
          },
          child: _PieceImage(
            level: widget.level,
            piece: piece,
            boardSize: geometry.board.size,
            placed: placed,
            lifted: dragCenter != null,
          ),
        ),
      ),
    );
  }
}

/// Menghitung posisi papan, sel, dan slot kepingan dari ruang yang tersedia.
class _BoardGeometry {
  _BoardGeometry(Size area, this.level) {
    const gap = 18.0;
    if (area.width > area.height) {
      final side = math.max(
        0.0,
        math.min(area.height - frame * 2, area.width * 0.56 - frame * 2),
      );
      board = Rect.fromLTWH(
        frame,
        (area.height - side) / 2,
        side,
        side,
      );
      final left = board.right + frame + gap;
      tray = Rect.fromLTRB(left, 0, math.max(left, area.width), area.height);
    } else {
      final side = math.max(
        0.0,
        math.min(area.width - frame * 2, area.height * 0.62 - frame * 2),
      );
      board = Rect.fromLTWH((area.width - side) / 2, frame, side, side);
      final top = board.bottom + frame + gap;
      tray = Rect.fromLTRB(0, top, area.width, math.max(top, area.height));
    }
    _fitSlots();
  }

  static const frame = 8.0;
  static const _trayPadding = 12.0;
  static const _slotGap = 12.0;

  final SusunGambarLevel level;
  late final Rect board;
  late final Rect tray;
  late int _slotColumns;
  late Size _slotSize;

  double get _cellWidth => board.width / level.columns;
  double get _cellHeight => board.height / level.rows;

  /// Memilih jumlah kolom yang membuat kepingan tampil sebesar mungkin.
  void _fitSlots() {
    var bestScale = -1.0;
    _slotColumns = 1;
    for (var columns = 1; columns <= level.pieceCount; columns++) {
      final rows = (level.pieceCount / columns).ceil();
      final width =
          (tray.width - _trayPadding * 2 - _slotGap * (columns - 1)) / columns;
      final height =
          (tray.height - _trayPadding * 2 - _slotGap * (rows - 1)) / rows;
      final scale = math.min(width / _cellWidth, height / _cellHeight);
      if (scale > bestScale) {
        bestScale = scale;
        _slotColumns = columns;
      }
    }
    final scale = bestScale.isFinite ? bestScale.clamp(0.0, 1.0) : 0.0;
    _slotSize = Size(_cellWidth * scale, _cellHeight * scale);
  }

  Rect cellRect(int piece) => Rect.fromLTWH(
    board.left + (piece % level.columns) * _cellWidth,
    board.top + (piece ~/ level.columns) * _cellHeight,
    _cellWidth,
    _cellHeight,
  );

  Rect slotRect(int slot) {
    final rows = (level.pieceCount / _slotColumns).ceil();
    final row = slot ~/ _slotColumns;
    final inRow = row == rows - 1
        ? level.pieceCount - row * _slotColumns
        : _slotColumns;
    final rowWidth = inRow * _slotSize.width + (inRow - 1) * _slotGap;
    final totalHeight = rows * _slotSize.height + (rows - 1) * _slotGap;
    return Offset(
          tray.center.dx -
              rowWidth / 2 +
              (slot % _slotColumns) * (_slotSize.width + _slotGap),
          tray.center.dy -
              totalHeight / 2 +
              row * (_slotSize.height + _slotGap),
        ) &
        _slotSize;
  }
}

class _PieceImage extends StatelessWidget {
  const _PieceImage({
    required this.level,
    required this.piece,
    required this.boardSize,
    required this.placed,
    required this.lifted,
  });

  final SusunGambarLevel level;
  final int piece;
  final Size boardSize;
  final bool placed;
  final bool lifted;

  static double _align(int index, int count) =>
      count == 1 ? 0 : -1 + 2 * index / (count - 1);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(placed ? 4 : 14);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: placed
            ? null
            : [
                BoxShadow(
                  color: const Color(0x40432B7A),
                  blurRadius: lifted ? 18 : 7,
                  offset: Offset(0, lifted ? 10 : 3),
                ),
              ],
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: Colors.white, width: placed ? 1.5 : 3),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox(
              width: boardSize.width / level.columns,
              height: boardSize.height / level.rows,
              child: OverflowBox(
                minWidth: boardSize.width,
                maxWidth: boardSize.width,
                minHeight: boardSize.height,
                maxHeight: boardSize.height,
                alignment: Alignment(
                  _align(piece % level.columns, level.columns),
                  _align(piece ~/ level.columns, level.rows),
                ),
                child: Image.asset(
                  level.image,
                  width: boardSize.width,
                  height: boardSize.height,
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.rows, required this.columns});

  final int rows;
  final int columns;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF7A76C)
      ..strokeWidth = 2;
    for (var c = 1; c < columns; c++) {
      final x = size.width * c / columns;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var r = 1; r < rows; r++) {
      final y = size.height * r / rows;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.rows != rows || oldDelegate.columns != columns;
}
