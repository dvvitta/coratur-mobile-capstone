import 'package:flutter/material.dart';

class LearningCard extends StatelessWidget {
  const LearningCard({
    super.key,
    required this.title,
    required this.gradient,
    required this.accentColor,
    this.icon,
    required this.imagePath,
    required this.onTap,
    this.imageAspectRatio = 1.5,
    this.compact = false,
  });

  final String title;
  final List<Color> gradient;
  final Color accentColor;
  final IconData? icon;
  final String imagePath;
  final VoidCallback onTap;

  /// Rasio area ilustrasi. Nilai lebih besar membuat kartu lebih pendek
  /// tanpa mengubah lebarnya.
  final double imageAspectRatio;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(compact ? 20 : 30);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: borderRadius,
        border: Border.all(color: const Color(0xD9FFFFFF), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.14),
            blurRadius: compact ? 14 : 20,
            offset: Offset(0, compact ? 6 : 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(
            padding: compact
                ? const EdgeInsets.fromLTRB(10, 8, 10, 8)
                : const EdgeInsets.fromLTRB(10, 12, 10, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: imageAspectRatio,
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Center(
                      child: Icon(
                        icon ?? Icons.school_rounded,
                        size: 38,
                        color: accentColor,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: compact ? 6 : 10),
                Row(
                  children: [
                    if (icon != null) ...[
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xCCFFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 15, color: accentColor),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Align(
                        alignment: Alignment.center,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Text(
                            title,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: compact ? 13 : 14,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF19162F),
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
