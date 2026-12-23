import 'package:flutter/material.dart';

import '../models/upload_option.dart';

/// Card opsi upload: icon circle ungu di kiri, teks di kanan.
class UploadOptionCard extends StatelessWidget {
  const UploadOptionCard({
    super.key,
    required this.option,
    required this.onTap,
    this.compact = false,
  });

  final UploadOption option;
  final VoidCallback? onTap;
  final bool compact;

  static const _purple = Color(0xFF7C4DFF);

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 16.0 : 20.0;
    final circleSize = compact ? 42.0 : 56.0;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        key: Key('upload_option_${option.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: compact
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: const Color(0xFFE8E4FF), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F7C4DFF),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
            color: Colors.white,
          ),
          child: Row(
            children: [
              // Icon circle
              Container(
                width: circleSize,
                height: circleSize,
                decoration: const BoxDecoration(
                  color: _purple,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  option.icon,
                  color: Colors.white,
                  size: compact ? 20 : 26,
                ),
              ),
              SizedBox(width: compact ? 12 : 16),

              // Teks
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: TextStyle(
                        fontSize: compact ? 15 : 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1A2E),
                      ),
                    ),
                    SizedBox(height: compact ? 2 : 4),
                    Text(
                      option.description,
                      style: TextStyle(
                        fontSize: compact ? 11.5 : 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF7A7A9A),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
