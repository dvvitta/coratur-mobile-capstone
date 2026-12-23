import 'package:flutter/material.dart';

import '../../../core/constants/breakpoints.dart';

/// Menampilkan popup kode kelas.
///
/// - Layar < 600px: bottom sheet dari bawah.
/// - Layar >= 600px: modal di tengah layar agar tidak membentang selebar
///   tablet di landscape.
Future<String?> showClassroomCodeSheet(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  if (size.width >= Breakpoints.compact) {
    final isShort = size.height < 520;
    return showDialog<String>(
      context: context,
      useRootNavigator: false,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: isShort ? 12 : 24,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isShort ? 440 : 520),
          child: const ClassroomCodeSheet(asDialog: true),
        ),
      ),
    );
  }

  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: false,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => const ClassroomCodeSheet(),
  );
}

class ClassroomCodeSheet extends StatefulWidget {
  const ClassroomCodeSheet({super.key, this.asDialog = false});

  /// True saat ditampilkan sebagai modal di tengah layar (tablet/landscape).
  final bool asDialog;

  @override
  State<ClassroomCodeSheet> createState() => _ClassroomCodeSheetState();
}

class _ClassroomCodeSheetState extends State<ClassroomCodeSheet> {
  static const int _codeLength = 6;
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _isComplete => _controller.text.trim().length == _codeLength;

  void _onJoin() {
    if (!_isComplete) return;
    final code = _controller.text.trim();
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final compact = widget.asDialog && screenHeight < 520;
    final text = _controller.text;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.asDialog) ...[
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDD6FE),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (compact) ...[
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.people_outline_rounded,
                  size: 20,
                  color: Color(0xFFB45309),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Masukkan Kode Kelas',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1E1B4B),
                        letterSpacing: -0.4,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Minta kode dari gurumu ya!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF736A8C),
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  key: const Key('classroom_close_button'),
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3EFFE),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF2B1E70),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  key: const Key('classroom_close_button'),
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3EFFE),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Color(0xFF2B1E70),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: Color(0xFFFEF3C7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.people_outline_rounded,
                size: 34,
                color: Color(0xFFB45309),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Masukkan Kode Kelas',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E1B4B),
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Minta kode dari gurumu ya!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF736A8C),
            ),
          ),
          const SizedBox(height: 24),
        ],
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _focusNode.requestFocus(),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: 0,
                child: TextField(
                  key: const Key('classroom_code_input'),
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: _codeLength,
                  autofocus: true,
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_codeLength, (index) {
                  final isFilled = index < text.length;
                  final isCurrent = index == text.length && _focusNode.hasFocus;
                  final char = isFilled ? text[index] : '';

                  return _buildPinBox(
                    char: char,
                    isFilled: isFilled,
                    isCurrent: isCurrent,
                    compact: compact,
                  );
                }),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 12 : 20),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: compact ? 10 : 14,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF3EFFE),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.visibility_outlined,
                size: compact ? 18 : 22,
                color: const Color(0xFF6C42F5),
              ),
              SizedBox(width: compact ? 10 : 12),
              Expanded(
                child: Text(
                  'Gurumu bisa melihat gambar dan bintangmu\nuntuk membantu belajarmu.',
                  style: TextStyle(
                    fontSize: compact ? 11.5 : 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF4C3B78),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 14 : 20),
        SizedBox(
          height: compact ? 44 : 52,
          child: FilledButton(
            key: const Key('classroom_join_button'),
            onPressed: _isComplete ? _onJoin : null,
            style: FilledButton.styleFrom(
              backgroundColor: _isComplete
                  ? const Color(0xFF6C42F5)
                  : const Color(0xFFDDD6FE),
              disabledBackgroundColor: const Color(0xFFDDD6FE),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(compact ? 14 : 16),
              ),
              elevation: 0,
            ),
            child: Text(
              'Gabung Kelas',
              style: TextStyle(
                fontSize: compact ? 14.5 : 16,
                fontWeight: FontWeight.w800,
                color: _isComplete ? Colors.white : const Color(0xFF7C3AED),
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.asDialog) {
      final maxHeight = screenHeight * (compact ? 0.92 : 0.86);
      return ConstrainedBox(
        key: const Key('classroom_sheet_root'),
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(compact ? 24 : 32),
            boxShadow: const [
              BoxShadow(
                color: Color(0x332B2160),
                blurRadius: 40,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              compact ? 20 : 24,
              compact ? 12 : 16,
              compact ? 20 : 24,
              (compact ? 16 : 24) + bottomInset,
            ),
            child: content,
          ),
        ),
      );
    }

    return Container(
      key: const Key('classroom_sheet_root'),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      child: content,
    );
  }

  Widget _buildPinBox({
    required String char,
    required bool isFilled,
    required bool isCurrent,
    bool compact = false,
  }) {
    return SizedBox(
      width: compact ? 42 : 48,
      height: compact ? 50 : 62,
      child: CustomPaint(
        painter: isFilled || isCurrent
            ? null
            : const DashedBorderPainter(
                color: Color(0xFFC4B5FD),
                borderRadius: 14,
                strokeWidth: 1.8,
                dashLength: 5,
                gapLength: 3.5,
              ),
        child: Container(
          decoration: BoxDecoration(
            color: isFilled ? const Color(0xFFECE7F9) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: isCurrent
                ? Border.all(color: const Color(0xFF6C42F5), width: 2)
                : isFilled
                ? Border.all(color: const Color(0xFFD4CCE8), width: 1.2)
                : null,
          ),
          alignment: Alignment.center,
          child: isFilled
              ? Text(
                  char,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1E1B4B),
                  ),
                )
              : isCurrent
              ? Container(width: 2, height: 24, color: const Color(0xFF6C42F5))
              : null,
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({
    required this.color,
    required this.borderRadius,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  final Color color;
  final double borderRadius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rrect);
    final dashedPath = Path();

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final nextDistance = distance + dashLength;
        dashedPath.addPath(
          metric.extractPath(distance, nextDistance.clamp(0.0, metric.length)),
          Offset.zero,
        );
        distance += dashLength + gapLength;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color ||
      borderRadius != oldDelegate.borderRadius ||
      strokeWidth != oldDelegate.strokeWidth ||
      dashLength != oldDelegate.dashLength ||
      gapLength != oldDelegate.gapLength;
}
