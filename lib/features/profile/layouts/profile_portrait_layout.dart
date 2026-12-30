import 'package:flutter/material.dart';

import '../../home/widgets/home_background.dart';
import '../models/profile_layout_data.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/profile_logout_button.dart';
import '../widgets/profile_settings_section.dart';
import '../widgets/profile_stats_row.dart';

/// Layout Profil untuk ponsel: satu kolom selebar layar.
///
/// Susunannya sama dengan tampilan portrait sebelumnya: judul, kartu info,
/// tiga kartu statistik, pengaturan, lalu tombol keluar akun.
class ProfilePortraitLayout extends StatelessWidget {
  const ProfilePortraitLayout({
    super.key,
    required this.data,
    required this.actions,
  });

  final ProfileLayoutData data;
  final ProfileLayoutActions actions;

  @override
  Widget build(BuildContext context) {
    return HomeBackground(
      child: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(overscroll: false),
        child: SingleChildScrollView(
          key: const Key('profile_portrait_layout'),
          primary: true,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Text(
                  'Profilku',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF30216D),
                    letterSpacing: -0.8,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ProfileInfoCard(
                  userName: data.userName,
                  levelTitle: data.levelTitle,
                  levelProgress: data.levelProgress,
                  remainingText: data.remainingText,
                  photo: data.photo,
                  onEditAvatar: actions.onEditAvatar,
                  onEditName: actions.onEditName,
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ProfileStatsRow(
                  drawings: data.drawings,
                  stars: data.stars,
                  badges: data.badges,
                  loading: data.isLoadingStats,
                  onBadgesTap: actions.onBadgesTap,
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ProfileSettingsSection(data: data, actions: actions),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ProfileLogoutButton(onTap: actions.onLogout),
              ),
              SizedBox(height: data.isEmbedded ? 112 : 32),
            ],
          ),
        ),
      ),
    );
  }
}
