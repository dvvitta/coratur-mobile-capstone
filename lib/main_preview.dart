/// Entry point khusus preview UI — JANGAN dipakai di production.
/// Jalankan dengan: flutter run -t lib/main_preview.dart
library;

import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/jelajah/screens/hitung_hewan_screen.dart';

void main() {
  runApp(const _PreviewApp());
}

class _PreviewApp extends StatelessWidget {
  const _PreviewApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Preview — Hitung Hewan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        backgroundColor: const Color(0xFF1E1E2C),
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 412, maxHeight: 917),
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(24)),
              child: HitungHewanScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
