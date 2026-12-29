import 'dart:io';

import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/badges/screens/badge_collection_screen.dart';
import 'features/history/screens/history_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/jelajah/screens/hitung_hewan_screen.dart';
import 'features/jelajah/screens/jelajah_screen.dart';
import 'features/jelajah/screens/kenali_huruf_screen.dart';
import 'features/jelajah/screens/susun_gambar_screen.dart';
import 'features/leaderboard/screens/leaderboard_screen.dart';
import 'features/missions/screens/missions_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/profile/services/profile_photo_service.dart';
import 'features/profile/widgets/change_profile_photo_sheet.dart';
import 'features/profile/widgets/classroom_code_sheet.dart';
import 'features/sketch_challenge/models/sketch_challenge_models.dart';
import 'features/sketch_challenge/screens/sketch_challenge_level_screen.dart';
import 'features/sketch_challenge/screens/sketch_challenge_result_screen.dart';
import 'features/sketch_challenge/screens/sketch_challenge_screen.dart';
import 'features/sketch_to_story/models/cerita_model.dart';
import 'features/sketch_to_story/screens/canvas_sketch_to_story_screen.dart';
import 'features/sketch_to_story/screens/cerita_screen.dart';
import 'features/sketch_to_story/screens/hasil_sketch_to_story_screen.dart';
import 'features/sketch_to_story/screens/memproses_gambar_preview_screen.dart';
import 'features/sketch_to_story/screens/sketch_to_story_screen.dart';
import 'features/sketch_to_story/screens/upload_gambar_screen.dart';

/// Entry point khusus preview Home, Misi & Profil — JANGAN dipakai di
/// production.
///
/// Tambahkan `?viewport=1280x720` pada URL untuk memaksa layout landscape
/// pada ukuran tertentu. Preview hanya mengecil bila jendela lebih kecil,
/// tidak pernah memperbesar, supaya ukuran yang terlihat sama dengan ukuran
/// aslinya.
///
/// Tambahkan `?page=missions` atau `?page=profile` untuk membuka halaman
/// selain Home. Tambahkan `?page=history` untuk membuka Riwayat.
/// Halaman lain: `leaderboard`, `badges`, `jelajah`, `hitung-hewan`,
/// `kenali-huruf`, `susun-gambar`, `levels`, `canvas`, `result`, `sketch-to-story`, `upload`,
/// `cerita`.
/// Tambahkan `?sheet=photo`, `?sheet=avatar`, atau `?sheet=classroom`
/// untuk menampilkan popup terkait.
void main() {
  final viewport = _previewViewport();
  final page = switch (Uri.base.queryParameters['page']) {
    'history' => const HistoryScreen(),
    'canvas' || 'sketch-challenge' => const SketchChallengeScreen(),
    'levels' || 'sketch-levels' => const SketchChallengeLevelScreen(),
    'result' || 'sketch-result' => SketchChallengeResultScreen(
      prompt: const SketchChallengePrompt(
        id: 'kupu_kupu',
        title: 'Kupu-Kupu',
        instruction: 'Ikuti garis putus - putus, gambar\nkupu-kupu!',
        stepText: '4/5',
      ),
      lines: const [
        DrawnLine(
          color: Color(0xFF7C4DFF),
          strokeWidth: 5,
          points: [
            Offset(148, 130),
            Offset(115, 112),
            Offset(85, 120),
            Offset(85, 178),
            Offset(145, 155),
          ],
        ),
        DrawnLine(
          color: Color(0xFF7C4DFF),
          strokeWidth: 5,
          points: [
            Offset(214, 130),
            Offset(248, 112),
            Offset(278, 120),
            Offset(278, 178),
            Offset(218, 155),
          ],
        ),
        DrawnLine(
          color: Color(0xFFF472B6),
          strokeWidth: 7,
          points: [Offset(180, 90), Offset(180, 185)],
        ),
      ],
      canvasSize: const Size(360, 240),
      scoreAdded: 30,
      // `?stars=1` / `?stars=2` untuk memeriksa animasi bintang.
      starsEarned: int.tryParse(Uri.base.queryParameters['stars'] ?? '') ?? 3,
      feedbackMessage: 'Kupu-kupumu sudah jadi!',
      onNext: () {},
      onRetry: () {},
    ),
    'loading' => const MemprosesGambarPreviewScreen(),
    'hasil' => HasilSketchToStoryScreen(imageFile: File('')),
    'cerita' => CeritaScreen(cerita: CeritaModel.mock()),
    'sketch-to-story' => const SketchToStoryScreen(),
    'story-canvas' => const CanvasSketchToStoryScreen(),
    'upload' => const UploadGambarScreen(),
    'missions' => const MissionsScreen(),
    'profile' => const ProfileScreen(),
    'leaderboard' || 'peringkat' => const LeaderboardScreen(),
    'badges' || 'badge' => const BadgeCollectionScreen(),
    'jelajah' => const JelajahScreen(),
    'hitung-hewan' || 'hitung' => const HitungHewanScreen(),
    'kenali-huruf' || 'huruf' => const KenaliHurufScreen(),
    'susun-gambar' || 'puzzle' => const SusunGambarScreen(),
    _ => const HomeScreen(),
  };
  final content = _withSheetPreview(page, Uri.base.queryParameters['sheet']);

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: viewport == null
          ? content
          : _FixedViewportPreview(viewport: viewport, child: content),
    ),
  );
}

/// Menampilkan popup di atas halaman contoh. Hanya untuk preview: popup
/// dirender langsung agar tetap berada di dalam viewport preview.
Widget _withSheetPreview(Widget page, String? sheet) {
  final sheetContent = switch (sheet) {
    'photo' => ChangeProfilePhotoSheet(
      service: ProfilePhotoService(),
      asDialog: true,
    ),
    'avatar' => ChangeProfilePhotoSheet(
      service: ProfilePhotoService(),
      asDialog: true,
      initialStep: ChangeProfilePhotoStep.avatar,
    ),
    'classroom' => const ClassroomCodeSheet(asDialog: true),
    _ => null,
  };
  if (sheetContent == null) return page;

  return Stack(
    fit: StackFit.expand,
    children: [
      page,
      const ColoredBox(color: Color(0x6B000000)),
      Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: sheet == 'classroom' ? 520 : 760,
          ),
          child: sheetContent,
        ),
      ),
    ],
  );
}

Size? _previewViewport() {
  final raw = Uri.base.queryParameters['viewport'];
  if (raw == null) return null;

  final parts = raw.toLowerCase().split('x');
  if (parts.length != 2) return null;

  final width = double.tryParse(parts[0]);
  final height = double.tryParse(parts[1]);
  if (width == null || height == null || width <= 0 || height <= 0) {
    return null;
  }
  return Size(width, height);
}

class _FixedViewportPreview extends StatelessWidget {
  const _FixedViewportPreview({required this.viewport, required this.child});

  final Size viewport;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFE9E6F5),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox.fromSize(
            size: viewport,
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(size: viewport, padding: EdgeInsets.zero),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
