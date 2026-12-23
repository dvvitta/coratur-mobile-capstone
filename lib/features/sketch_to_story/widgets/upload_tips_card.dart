import 'package:flutter/material.dart';

/// Card tips di bagian bawah halaman Unggah Gambar.
class UploadTipsCard extends StatelessWidget {
  const UploadTipsCard({super.key, this.compact = false});

  final bool compact;

  static const _tips = [
    'Gunakan gambar yang jelas dan terang',
    'Pastikan objek dalam kotak',
    'Format yang didukung: JPG, PNG',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: compact
          ? const EdgeInsets.fromLTRB(12, 10, 12, 10)
          : const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EEFF),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: const Color(0xFFDDD5FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Tips
          Row(
            children: [
              Icon(
                Icons.lightbulb_rounded,
                color: const Color(0xFF7C4DFF),
                size: compact ? 17 : 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Tips',
                style: TextStyle(
                  fontSize: compact ? 14 : 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 6 : 10),

          // Daftar tips
          ..._tips.map(
            (tip) => Padding(
              padding: EdgeInsets.only(bottom: compact ? 3 : 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: TextStyle(
                      fontSize: compact ? 11.5 : 13,
                      color: const Color(0xFF7A7A9A),
                      height: 1.4,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(
                        fontSize: compact ? 11.5 : 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF7A7A9A),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
