import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/asset_paths.dart';

/// Loader satu halaman: krayon melompat dengan tiga titik di bawahnya.
class AppLoader extends StatefulWidget {
  const AppLoader({super.key, this.message = 'Sebentar ya...'});

  final String message;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  static const _dotColors = [
    Color(0xFFFFC928),
    Color(0xFFFF6B8A),
    Color(0xFF7C4DFF),
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Tinggi lompatan 0..1; [delay] menggeser fasenya.
  double _bounce(double delay) =>
      math.sin(((_controller.value - delay) % 1) * math.pi);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: 'Sedang memuat',
        // Mengecil otomatis di area yang pendek.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedBuilder(
            animation: _controller,
            child: Image.asset(
              AssetPaths.historyCrayonMascot,
              width: 96,
              height: 96,
              fit: BoxFit.contain,
            ),
            builder: (context, mascot) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 14),
                Transform.translate(
                  offset: Offset(0, -14 * _bounce(0)),
                  child: mascot,
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, color) in _dotColors.indexed)
                      Transform.translate(
                        offset: Offset(0, -6 * _bounce(0.15 * (index + 1))),
                        child: Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  widget.message,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B558B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
