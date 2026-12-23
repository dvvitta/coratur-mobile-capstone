import 'package:flutter/material.dart';

class MissionsHeader extends StatelessWidget {
  const MissionsHeader({
    super.key,
    required this.onBack,
    this.subtitle,
    this.compact = false,
  });

  final VoidCallback onBack;

  /// Kalimat pendukung di bawah judul. Hanya dipakai layout landscape.
  final String? subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Misi',
                style: TextStyle(
                  fontSize: compact ? 19 : 24,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: compact ? 1 : 3),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 11.5 : 13.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B6880),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        TextButton(
          key: const Key('missions_back_button'),
          onPressed: onBack,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF5B34EA),
            textStyle: TextStyle(
              fontSize: compact ? 13 : 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Kembali'),
              SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 20),
            ],
          ),
        ),
      ],
    );
  }
}
