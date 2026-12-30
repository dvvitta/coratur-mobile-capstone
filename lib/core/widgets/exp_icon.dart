import 'package:flutter/material.dart';

/// Ikon EXP. Ikon bintang hanya dipakai untuk nilai gambar 1–3.
class ExpIcon extends StatelessWidget {
  const ExpIcon({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFA48BFF), Color(0xFF6438F0)],
      ),
    ),
    child: Icon(Icons.bolt_rounded, size: size * 0.78, color: Colors.white),
  );
}
