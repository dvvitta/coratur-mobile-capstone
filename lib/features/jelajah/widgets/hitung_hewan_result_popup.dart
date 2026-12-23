import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import 'hitung_hewan_layout.dart';

class HitungHewanResultPopup extends StatelessWidget {
  const HitungHewanResultPopup({
    super.key,
    required this.layout,
    required this.isCorrect,
    required this.onAction,
  });

  final HitungHewanDesignLayout layout;
  final bool isCorrect;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final isLandscape = layout.size.width > layout.size.height;
    final scale = isLandscape
        ? math.min(layout.size.width / 412, layout.size.height / 450).clamp(
            0.7,
            1.1,
          )
        : math.min(layout.size.width / 412, layout.size.height / 917);
    final badgeSize = 88 * scale;

    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: AnimatedScale(
            scale: 1,
            duration: const Duration(milliseconds: 320),
            curve: Curves.elasticOut,
            child: SizedBox(
              key: const Key('hitung_hewan_result_popup'),
              width: 330 * scale,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  // Kartu Utama
                  Container(
                    margin: EdgeInsets.only(top: badgeSize / 2),
                    padding: EdgeInsets.fromLTRB(
                      20 * scale,
                      (badgeSize / 2) + 12 * scale,
                      20 * scale,
                      20 * scale,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32 * scale),
                      border: Border.all(
                        color: isCorrect
                            ? const Color(0xFFD4F8DE)
                            : const Color(0xFFFFE0E6),
                        width: 3 * scale,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isCorrect
                                  ? const Color(0xFF2EC46B)
                                  : const Color(0xFFFF5271))
                              .withValues(alpha: 0.22),
                          blurRadius: 26 * scale,
                          offset: Offset(0, 10 * scale),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isCorrect ? 'Hore, Benar!' : 'Belum Tepat',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isCorrect
                                ? const Color(0xFF208A3F)
                                : const Color(0xFFDE3B5C),
                            fontSize: 24 * scale,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 6 * scale),
                        Text(
                          isCorrect
                              ? 'Kamu berhasil menghitung hewannya.'
                              : 'Yuk hitung pelan-pelan lagi.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF6B6582),
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                        SizedBox(height: 22 * scale),
                        // Tombol Aksi 3D style
                        Container(
                          width: double.infinity,
                          height: 50 * scale,
                          decoration: BoxDecoration(
                            color: isCorrect
                                ? const Color(0xFF2EC46B)
                                : const Color(0xFF7C4DFF),
                            borderRadius: BorderRadius.circular(18 * scale),
                            boxShadow: [
                              BoxShadow(
                                color: isCorrect
                                    ? const Color(0xFF1D8C48)
                                    : const Color(0xFF5324C7),
                                offset: Offset(0, 4 * scale),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              key: const Key(
                                'hitung_hewan_result_action_button',
                              ),
                              borderRadius: BorderRadius.circular(18 * scale),
                              onTap: onAction,
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      isCorrect ? 'Lanjut' : 'Coba Lagi',
                                      style: TextStyle(
                                        fontSize: 16 * scale,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    SizedBox(width: 8 * scale),
                                    Icon(
                                      isCorrect
                                          ? Icons.arrow_forward_rounded
                                          : Icons.replay_rounded,
                                      color: Colors.white,
                                      size: 20 * scale,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badge Karakter / Ikon Mengambang di Atas
                  Positioned(
                    top: 0,
                    child: Container(
                      width: badgeSize,
                      height: badgeSize,
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? const Color(0xFFFFF9E6)
                            : const Color(0xFFFFEEF1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCorrect
                              ? const Color(0xFFFFD43F)
                              : const Color(0xFFFFB3C1),
                          width: 4 * scale,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isCorrect
                                    ? const Color(0xFFF5B300)
                                    : const Color(0xFFFF5271))
                                .withValues(alpha: 0.28),
                            blurRadius: 16 * scale,
                            offset: Offset(0, 6 * scale),
                          ),
                        ],
                      ),
                      child: Center(
                        child: isCorrect
                            ? Image.asset(
                                AssetPaths.star,
                                width: 58 * scale,
                                height: 58 * scale,
                              )
                            : Icon(
                                Icons.refresh_rounded,
                                color: const Color(0xFFFF5271),
                                size: 48 * scale,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HitungHewanSuccessBanner extends StatelessWidget {
  const HitungHewanSuccessBanner({
    super.key,
    required this.layout,
    required this.showSuccess,
    this.inline = false,
  });

  final HitungHewanDesignLayout layout;
  final bool showSuccess;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final s = inline ? 0.92 : layout.scale;
    final banner = IgnorePointer(
      child: AnimatedOpacity(
        opacity: showSuccess ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        child: Center(
          child: Container(
            key: const Key('hitung_hewan_success_banner'),
            padding: EdgeInsets.symmetric(
              horizontal: 18 * s,
              vertical: 10 * s,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24 * s),
              border: Border.all(
                color: const Color(0xFFC7F3D5),
                width: 2 * s,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x332EC46B),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24 * s,
                  height: 24 * s,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2EC46B),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 16 * s,
                  ),
                ),
                SizedBox(width: 8 * s),
                Text(
                  'Hebat! Jawabanmu benar',
                  style: TextStyle(
                    fontSize: 13.5 * s,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF289445),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (inline) return banner;
    return Positioned(
      left: 0,
      right: 0,
      top: layout.topOf(617) - 60 * layout.scale,
      child: banner,
    );
  }
}
