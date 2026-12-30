import 'package:flutter/material.dart';

import '../models/profile_layout_data.dart';
import 'profile_joined_classroom_card.dart';
import 'profile_setting_card.dart';

/// Bagian "Pengaturan" halaman Profil: judul dan deretan kartu pengaturan.
///
/// Dipakai layout portrait dan landscape agar isi serta aksinya konsisten.
class ProfileSettingsSection extends StatelessWidget {
  const ProfileSettingsSection({
    super.key,
    required this.data,
    required this.actions,
    this.compact = false,
  });

  final ProfileLayoutData data;
  final ProfileLayoutActions actions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final gap = compact ? 8.0 : 12.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Pengaturan',
          style: TextStyle(
            fontSize: compact ? 16 : 20,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF1E1B4B),
            letterSpacing: -0.4,
          ),
        ),
        SizedBox(height: gap),
        ProfileSettingCard(
          icon: Icons.volume_up_rounded,
          iconBgColor: const Color(0xFFE2FBEA),
          iconColor: const Color(0xFF10BD8A),
          title: 'Suara',
          compact: compact,
          trailing: ProfileCustomSwitch(
            key: const Key('profile_switch_sound'),
            value: data.isSoundEnabled,
            onChanged: actions.onToggleSound,
          ),
        ),
        SizedBox(height: gap),
        ProfileSettingCard(
          icon: Icons.music_note_rounded,
          iconBgColor: const Color(0xFFEBE6FC),
          iconColor: const Color(0xFF6D3FE0),
          title: 'Musik',
          compact: compact,
          trailing: ProfileCustomSwitch(
            key: const Key('profile_switch_music'),
            value: data.isMusicEnabled,
            onChanged: actions.onToggleMusic,
          ),
        ),
        SizedBox(height: gap),
        if (data.hasJoinedClassroom)
          ProfileJoinedClassroomCard(
            className: data.joinedClassName!,
            teacherName: data.joinedTeacherName ?? 'Guru: Bu Asri',
            onTap: actions.onJoinedClassroomTap,
          )
        else
          ProfileSettingCard(
            icon: Icons.school_rounded,
            iconBgColor: const Color(0xFFFFF4D6),
            iconColor: const Color(0xFFF59E0B),
            title: 'Kode Ruang Kelas',
            compact: compact,
            onTap: actions.onOpenClassroomCode,
            trailing: const ProfileChevronButton(),
          ),
        if (actions.onChangePassword case final onChangePassword?) ...[
          SizedBox(height: gap),
          ProfileSettingCard(
            key: const Key('profile_change_password'),
            icon: Icons.lock_outline_rounded,
            iconBgColor: const Color(0xFFFFE4EA),
            iconColor: const Color(0xFFE11D48),
            title: 'Ganti Password',
            compact: compact,
            onTap: onChangePassword,
            trailing: const ProfileChevronButton(),
          ),
        ],
        SizedBox(height: gap),
        ProfileSettingCard(
          icon: Icons.help_outline_rounded,
          iconBgColor: const Color(0xFFE0F2FE),
          iconColor: const Color(0xFF0284C7),
          title: 'Bantuan',
          compact: compact,
          onTap: actions.onOpenHelp,
          trailing: const ProfileChevronButton(),
        ),
      ],
    );
  }
}
