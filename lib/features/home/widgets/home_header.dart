import 'package:flutter/material.dart';

import '../../../core/constants/asset_paths.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../profile/models/profile_photo.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.userName,
    this.profilePhoto,
    required this.onNotification,
    this.subtitle,
    this.trailing,
    this.compact = false,
  });

  final String userName;
  final ProfilePhoto? profilePhoto;
  final VoidCallback onNotification;

  /// Kalimat penyemangat di bawah sapaan. Hanya dipakai layout landscape.
  final String? subtitle;

  /// Widget tambahan di sisi kanan, misalnya ringkasan level & bintang.
  final Widget? trailing;

  /// Varian ringkas untuk HP landscape yang tingginya pendek.
  final bool compact;

  Widget _buildAvatar() {
    final avatarSize = compact ? 40.0 : 52.0;
    final activePhoto = profilePhoto;
    final bytes = activePhoto?.bytes;
    if (activePhoto != null && activePhoto.isCustom && bytes != null) {
      return Image.memory(
        bytes,
        width: avatarSize,
        height: avatarSize,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );
    }

    final assetPath = activePhoto?.assetPath ?? AssetPaths.userAvatar;
    return Image.asset(
      assetPath,
      width: avatarSize,
      height: avatarSize,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => SizedBox(
        width: avatarSize,
        height: avatarSize,
        child: ColoredBox(
          color: const Color(0xFFFDF3DC),
          child: Icon(
            Icons.face_rounded,
            color: const Color(0xFF7042F5),
            size: compact ? 22 : 26,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: compact
          ? const EdgeInsets.fromLTRB(16, 4, 16, 4)
          : const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          GlassSurface(
            radius: compact ? 24 : 30,
            blur: 16,
            padding: EdgeInsets.all(compact ? 2.5 : 3),
            shadows: const [
              BoxShadow(
                color: Color(0x1443309A),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
            child: ClipOval(child: _buildAvatar()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(text: 'Halo, '),
                              TextSpan(
                                text: userName,
                                style: const TextStyle(
                                  color: Color(0xFF7042F5),
                                ),
                              ),
                              const TextSpan(text: '!'),
                            ],
                          ),
                          key: const Key('home_user_greeting'),
                          style: TextStyle(
                            fontSize: compact ? 19 : 24,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF19162F),
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text('✨', style: TextStyle(fontSize: compact ? 15 : 18)),
                      ],
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: compact ? 1 : 3),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 11.5 : 13.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B6880),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: compact ? 10 : 16),
            trailing!,
          ],
          SizedBox(width: compact ? 8 : 12),
          _NotificationButton(onTap: onNotification, compact: compact),
        ],
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.onTap, this.compact = false});

  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 40.0 : 50.0;
    return GlassSurface(
      radius: compact ? 20 : 26,
      blur: 18,
      padding: EdgeInsets.zero,
      shadows: const [
        BoxShadow(
          color: Color(0x147042F5),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          key: const Key('home_notification_button'),
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Stack(
            children: [
              SizedBox(
                width: buttonSize,
                height: buttonSize,
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: const Color(0xFF4B3BA8),
                  size: compact ? 20 : 24,
                ),
              ),
              Positioned(
                top: compact ? 9 : 12,
                right: compact ? 10 : 13,
                child: Container(
                  width: compact ? 7.5 : 9,
                  height: compact ? 7.5 : 9,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF5A6E),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
