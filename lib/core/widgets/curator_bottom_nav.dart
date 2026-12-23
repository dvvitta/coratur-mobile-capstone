import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../constants/app_routes.dart';
import '../responsive/app_layout_mode.dart';

/// Tab index yang digunakan di seluruh app.
abstract final class NavIndex {
  static const home = 0;
  static const leaderboard = 1;
  static const history = 2;
  static const profile = 3;
}

const double _navBarHeight = 80;
const double _navPillHeight = 58;
const double _navMaxWidth = 720;

/// Bottom navigation bar pill-style dengan blur background.
///
/// Menampilkan 4 tab: Beranda, Peringkat, Riwayat, Profil.
/// Ikon dibuat besar dan diberi label agar mudah dikenali anak.
/// Pill aktif bergerak dengan AnimatedPositioned.
class CuratorBottomNav extends StatelessWidget {
  const CuratorBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// Navigasi standar antar tab ketika screen dibuka mandiri (tidak di dalam shell).
  static void navigateTo(BuildContext context, int index) {
    switch (index) {
      case NavIndex.home:
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        break;
      case NavIndex.leaderboard:
        Navigator.of(context).pushReplacementNamed(AppRoutes.leaderboard);
        break;
      case NavIndex.history:
        Navigator.of(context).pushReplacementNamed(AppRoutes.history);
        break;
      case NavIndex.profile:
        Navigator.of(context).pushReplacementNamed(AppRoutes.profile);
        break;
    }
  }

  static const _tabs = [
    _TabSpec(
      key: Key('nav_home_button'),
      icon: Icons.home_rounded,
      label: 'Beranda',
    ),
    _TabSpec(
      key: Key('nav_leaderboard_button'),
      icon: Icons.leaderboard_rounded,
      label: 'Peringkat',
    ),
    _TabSpec(
      key: Key('nav_history_button'),
      icon: Icons.history_rounded,
      label: 'Riwayat',
    ),
    _TabSpec(
      key: Key('nav_profile_button'),
      icon: Icons.person_rounded,
      label: 'Profil',
    ),
  ];

  static const _tabCount = 4;

  @override
  Widget build(BuildContext context) {
    final isLandscape = resolveAppLayoutMode(
      MediaQuery.sizeOf(context),
    ).isLandscape;
    final barHeight = isLandscape ? 56.0 : _navBarHeight;
    final pillHeight = isLandscape ? 44.0 : _navPillHeight;
    final maxWidth = isLandscape ? 480.0 : _navMaxWidth;
    final outerRadius = isLandscape ? 26.0 : 33.0;
    final pillRadius = isLandscape ? 20.0 : 26.0;
    final bottomMargin = isLandscape ? 8.0 : 12.0;

    return SafeArea(
      top: false,
      minimum: EdgeInsets.fromLTRB(20, 0, 20, bottomMargin),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            height: barHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(outerRadius)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F7042F5),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(outerRadius)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xA6FFFFFF),
                    borderRadius: BorderRadius.all(Radius.circular(outerRadius)),
                    border: Border.all(color: const Color(0xCCFFFFFF)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final slotWidth = constraints.maxWidth / _tabCount;
                      final pillWidth = math.min(
                        isLandscape ? 80.0 : 88.0,
                        slotWidth - 8,
                      );
                      final pillLeft =
                          slotWidth * selectedIndex +
                          (slotWidth - pillWidth) / 2;

                      return Stack(
                        children: [
                          // Pill aktif bergerak
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            left: pillLeft,
                            top: (barHeight - pillHeight) / 2,
                            width: pillWidth,
                            height: pillHeight,
                            child: _ActivePill(radius: pillRadius),
                          ),

                          // Tab items
                          Row(
                            children: List.generate(
                              _tabCount,
                              (i) => Expanded(
                                child: _NavTabItem(
                                  spec: _tabs[i],
                                  isSelected: selectedIndex == i,
                                  compact: isLandscape,
                                  barHeight: barHeight,
                                  pillRadius: pillRadius,
                                  onTap: () => onDestinationSelected(i),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ActivePill  — dekorasi gradient pill yang bergerak
// ─────────────────────────────────────────────────────────────────────────────

class _ActivePill extends StatelessWidget {
  const _ActivePill({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B5CF6), Color(0xFF6D3FE0)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x527042F5),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _NavTabItem  — satu tab: ikon + label dengan animasi warna
// ─────────────────────────────────────────────────────────────────────────────

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.spec,
    required this.isSelected,
    required this.compact,
    required this.barHeight,
    required this.pillRadius,
    required this.onTap,
  });

  final _TabSpec spec;
  final bool isSelected;
  final bool compact;
  final double barHeight;
  final double pillRadius;
  final VoidCallback onTap;

  static const _colorActive = Colors.white;

  /// Ungu tua, bukan lavender pucat, agar label tetap terbaca jelas.
  static const _colorInactive = Color(0xFF63529F);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: spec.key,
        borderRadius: BorderRadius.all(Radius.circular(pillRadius)),
        onTap: onTap,
        child: SizedBox(
          height: barHeight,
          child: Center(
            child: TweenAnimationBuilder<Color?>(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              tween: ColorTween(
                begin: isSelected ? _colorInactive : _colorActive,
                end: isSelected ? _colorActive : _colorInactive,
              ),
              builder: (context, color, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(spec.icon, size: compact ? 22 : 28, color: color),
                  SizedBox(height: compact ? 1 : 3),
                  Text(
                    spec.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 10.5 : 11.5,
                      fontWeight: FontWeight.w800,
                      color: color,
                      letterSpacing: -0.1,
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

// ─────────────────────────────────────────────────────────────────────────────
// _TabSpec  — data konfigurasi satu tab (immutable)
// ─────────────────────────────────────────────────────────────────────────────

class _TabSpec {
  const _TabSpec({required this.key, required this.icon, required this.label});

  final Key key;
  final IconData icon;
  final String label;
}
