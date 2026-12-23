import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import '../../../core/widgets/glass_surface.dart';

class HomeSketchToStoryBanner extends StatelessWidget {
  const HomeSketchToStoryBanner({
    super.key,
    required this.onTap,
    this.large = false,
    this.compact = false,
  });

  final VoidCallback onTap;

  /// Varian besar untuk layout landscape: ilustrasi dan tipografi diskalakan
  /// agar sebanding dengan kartu belajar di atasnya.
  final bool large;

  /// Varian ringkas untuk HP landscape yang tingginya pendek.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final illustration = Image.asset(
      AssetPaths.sketchToStory,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Icon(
        Icons.auto_stories_rounded,
        color: Color(0xFF7042F5),
        size: 48,
      ),
    );

    return GlassSurface(
      radius: large ? 26 : (compact ? 20 : 30),
      blur: 22,
      padding: EdgeInsets.zero,
      borderColor: const Color(0xE6FFFFFF),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFDCEBFF), Color(0xFFE9F3FF), Color(0xFFE9E4FF)],
      ),
      shadows: const [
        BoxShadow(
          color: Color(0x125B8DEF),
          blurRadius: 24,
          offset: Offset(0, 8),
        ),
      ],
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('home_banner_sketch_to_story'),
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(top: 14, right: 14, child: IgnorePointer()),
              SizedBox(
                // Varian landscape sengaja dibuat pendek agar tidak mendominasi
                // layar; lebarnya tetap mengikuti kolom konten.
                height: large ? 168 : (compact ? 104 : null),
                child: Padding(
                  padding: large
                      ? const EdgeInsets.fromLTRB(16, 12, 20, 12)
                      : compact
                      ? const EdgeInsets.fromLTRB(12, 8, 14, 8)
                      : const EdgeInsets.fromLTRB(14, 12, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: large ? 4 : 5,
                        child: large
                            ? illustration
                            : SizedBox(
                                height: compact ? 84 : 112,
                                child: illustration,
                              ),
                      ),
                      SizedBox(width: large ? 16 : 12),
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _scaledText(
                              'Sketch-to-Story',
                              TextStyle(
                                fontSize: large ? 24 : (compact ? 16 : 19),
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF19162F),
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: compact ? 2 : 4),
                            _scaledText(
                              'Ubah gambarmu jadi cerita',
                              TextStyle(
                                fontSize: large ? 13.5 : (compact ? 11.5 : 12.5),
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF6B6880),
                              ),
                            ),
                            SizedBox(height: large ? 10 : (compact ? 8 : 12)),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: compact
                                      ? const EdgeInsets.fromLTRB(14, 7, 10, 7)
                                      : const EdgeInsets.fromLTRB(
                                          18,
                                          10,
                                          14,
                                          10,
                                        ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF8B5CF6),
                                        Color(0xFF6D3FE0),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      compact ? 18 : 22,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x4D7042F5),
                                        blurRadius: 14,
                                        offset: Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Mulai Bercerita',
                                        style: TextStyle(
                                          fontSize: large
                                              ? 13.5
                                              : (compact ? 12 : 13),
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: compact ? 4 : 6),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: large ? 20 : (compact ? 16 : 18),
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scaledText(String text, TextStyle style) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(text, maxLines: 1, style: style),
      ),
    );
  }
}
