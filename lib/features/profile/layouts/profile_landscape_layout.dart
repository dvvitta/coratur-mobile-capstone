import 'package:flutter/material.dart';

import '../../../core/constants/breakpoints.dart';
import '../../home/widgets/home_background.dart';
import '../models/profile_layout_data.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/profile_logout_button.dart';
import '../widgets/profile_settings_section.dart';
import '../widgets/profile_stats_row.dart';

/// Layout Profil untuk tablet dan layar lebar (>= [Breakpoints.expanded]).
///
/// Dua kolom dengan lebar seimbang yang memenuhi layar:
/// - kiri: kartu info pengguna, tiga kartu statistik, dan tombol keluar;
/// - kanan: seluruh pengaturan (suara, musik, kelas, bantuan).
///
/// Lebar kolom dibuat seimbang supaya kartu info tidak membentang terlalu
/// panjang dan deretan pengaturan tidak terasa seperti kolom sempit.
/// Ponsel yang diputar tetap memakai layout portrait agar target sentuh tetap
/// besar.
class ProfileLandscapeLayout extends StatelessWidget {
  const ProfileLandscapeLayout({
    super.key,
    required this.data,
    required this.actions,
    this.compact = false,
  });

  static const double _wideColumnGap = 24;
  static const double _compactColumnGap = 16;

  final ProfileLayoutData data;
  final ProfileLayoutActions actions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompactWidth = screenWidth < Breakpoints.medium;
    final horizontalPadding = compact ? 16.0 : (isCompactWidth ? 20.0 : 28.0);
    final columnGap = compact
        ? 14.0
        : (isCompactWidth ? _compactColumnGap : _wideColumnGap);

    return HomeBackground(
      child: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(overscroll: false),
        child: SingleChildScrollView(
          key: const Key('profile_landscape_layout'),
          primary: true,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            compact ? 10 : 18,
            horizontalPadding,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Profilku',
                style: TextStyle(
                  fontSize: compact ? 22 : 30,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF30216D),
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: compact ? 2 : 3),
              Text(
                'Kelola profil dan pengaturanmu di sini',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 12 : 13.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B6880),
                ),
              ),
              SizedBox(height: compact ? 12 : 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildIdentityColumn()),
                  SizedBox(width: columnGap),
                  Expanded(
                    child: ProfileSettingsSection(
                      data: data,
                      actions: actions,
                      compact: compact,
                    ),
                  ),
                ],
              ),
              SizedBox(height: data.isEmbedded ? 112 : (compact ? 92 : 32)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ProfileInfoCard(
          userName: data.userName,
          levelTitle: data.levelTitle,
          levelProgress: data.levelProgress,
          remainingText: data.remainingText,
          photo: data.photo,
          onEditAvatar: actions.onEditAvatar,
          onEditName: actions.onEditName,
          compact: compact,
        ),
        SizedBox(height: compact ? 10 : 18),
        ProfileStatsRow(
          drawings: data.drawings,
          stars: data.stars,
          badges: data.badges,
          loading: data.isLoadingStats,
          onBadgesTap: actions.onBadgesTap,
          compact: compact,
        ),
        SizedBox(height: compact ? 12 : 20),
        ProfileLogoutButton(onTap: actions.onLogout, compact: compact),
      ],
    );
  }
}
