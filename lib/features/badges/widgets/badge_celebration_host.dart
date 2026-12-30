import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/services/sfx_service.dart';
import '../../../core/widgets/success_celebration.dart';
import '../controllers/badge_celebration_controller.dart';

/// Menampilkan popup badge baru dan misi selesai di atas halaman mana pun. Dipasang di
/// `MaterialApp.builder`, jadi tidak ikut tertutup saat halaman berpindah.
class BadgeCelebrationHost extends StatelessWidget {
  const BadgeCelebrationHost({
    super.key,
    required this.controller,
    required this.child,
  });

  final BadgeCelebrationController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      child: child,
      builder: (context, child) {
        final current = controller.current;
        return Stack(
          fit: StackFit.expand,
          children: [child!, if (current != null) _buildCard(current)],
        );
      },
    );
  }

  Widget _buildCard(Celebration celebration) => switch (celebration) {
    BadgeCelebration(:final badge) => _CelebrationPopup(
      key: ValueKey('badge_${badge.id}'),
      cardKey: const Key('badge_celebration'),
      sfx: Sfx.badge,
      headline: 'Kamu dapat badge baru!',
      imagePath: badge.assetPath,
      name: badge.name,
      description: badge.description,
      borderColor: badge.cardColor,
      onDismiss: controller.dismissCurrent,
      onOpenCollection: () {
        controller.clear();
        controller.navigatorKey.currentState?.pushNamed(AppRoutes.badges);
      },
    ),
    MissionCelebration(:final mission) => _CelebrationPopup(
      key: ValueKey('mission_${mission.id}'),
      cardKey: const Key('mission_celebration'),
      sfx: Sfx.mission,
      headline: 'Misi selesai!',
      imagePath: mission.iconPath,
      name: mission.title,
      description: 'Hebat, kamu menuntaskan misi ${mission.category}!',
      borderColor: const Color(0xFFC7F2D5),
      onDismiss: controller.dismissCurrent,
    ),
  };
}

class _CelebrationPopup extends StatelessWidget {
  const _CelebrationPopup({
    super.key,
    required this.cardKey,
    required this.sfx,
    required this.headline,
    required this.imagePath,
    required this.name,
    required this.description,
    required this.borderColor,
    required this.onDismiss,
    this.onOpenCollection,
  });

  final Key cardKey;
  final Sfx sfx;
  final String headline;
  final String imagePath;
  final String name;
  final String description;
  final Color borderColor;
  final VoidCallback onDismiss;

  /// Null berarti tombol koleksi tidak ditampilkan.
  final VoidCallback? onOpenCollection;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: cardKey,
      color: Colors.black.withValues(alpha: 0.55),
      child: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: SuccessStage(
          sfx: sfx,
          // Mengecil otomatis di HP landscape yang pendek.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              width: 320,
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: borderColor, width: 5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFC2500A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.3, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Image.asset(
                      imagePath,
                      width: 190,
                      height: 190,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 27,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF30216D),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B6582),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      key: const Key('badge_celebration_dismiss'),
                      onPressed: onDismiss,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF7042F5),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      // Gaya di Text agar font tema (Poppins) tetap terpakai.
                      child: const Text(
                        'Hore!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  if (onOpenCollection != null)
                    TextButton(
                      key: const Key('badge_celebration_open'),
                      onPressed: onOpenCollection,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF7042F5),
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text(
                        'Lihat koleksiku',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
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
