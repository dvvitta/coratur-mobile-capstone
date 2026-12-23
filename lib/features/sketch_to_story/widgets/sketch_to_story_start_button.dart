import 'package:flutter/material.dart';

/// Tombol "Mulai Sekarang" full-width dengan gradient ungu.
class SketchToStoryStartButton extends StatelessWidget {
  const SketchToStoryStartButton({
    super.key,
    required this.onTap,
    this.compact = false,
  });

  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 24.0 : 32.0;
    final enabled = onTap != null;
    final foregroundColor = enabled ? Colors.white : const Color(0xFF9E9BB0);
    return SizedBox(
      width: double.infinity,
      height: compact ? 44 : 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: enabled ? null : const Color(0xFFE6E4F0),
          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF9C6DFF)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          boxShadow: enabled
              ? const [
                  BoxShadow(
                    color: Color(0x447C4DFF),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(radius),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Mulai Sekarang',
                  style: TextStyle(
                    color: foregroundColor,
                    fontSize: compact ? 14.5 : 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: foregroundColor,
                  size: compact ? 18 : 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
