import 'package:flutter/material.dart';

import '../models/profile_photo.dart';

/// Kartu informasi profil: avatar, nama, level, dan progres.
class ProfileInfoCard extends StatelessWidget {
  const ProfileInfoCard({
    super.key,
    required this.userName,
    required this.levelTitle,
    required this.levelProgress,
    required this.remainingText,
    required this.onEditAvatar,
    this.photo,
    this.onEditName,
    this.compact = false,
  });

  final String userName;
  final String levelTitle;
  final double levelProgress;
  final String remainingText;
  final VoidCallback onEditAvatar;
  final VoidCallback? onEditName;

  /// Foto profil aktif. Bila null, memakai avatar bawaan.
  final ProfilePhoto? photo;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: compact
          ? const EdgeInsets.fromLTRB(12, 12, 14, 12)
          : const EdgeInsets.fromLTRB(16, 18, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0x99FFFFFF),
        borderRadius: BorderRadius.circular(compact ? 20 : 30),
        border: Border.all(color: const Color(0xE6FFFFFF), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x147042F5),
            blurRadius: 26,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _Avatar(photo: photo, onEditAvatar: onEditAvatar, compact: compact),
          SizedBox(width: compact ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 18 : 24,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF30216D),
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                    if (onEditName != null)
                      IconButton(
                        key: const Key('profile_edit_name_button'),
                        tooltip: 'Ganti nama',
                        onPressed: onEditName,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.edit_rounded,
                          size: compact ? 16 : 19,
                          color: const Color(0xFF7042F5),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: compact ? 5 : 8),
                _LevelPill(label: levelTitle, compact: compact),
                SizedBox(height: compact ? 6 : 10),
                _LevelProgress(value: levelProgress, compact: compact),
                SizedBox(height: compact ? 5 : 8),
                Text(
                  remainingText,
                  style: TextStyle(
                    fontSize: compact ? 11.5 : 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF77758A),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.onEditAvatar, this.photo, this.compact = false});

  final VoidCallback onEditAvatar;
  final ProfilePhoto? photo;
  final bool compact;

  Widget _buildImage() {
    final activePhoto = photo;
    final bytes = activePhoto?.bytes;
    if (activePhoto != null && activePhoto.isCustom && bytes != null) {
      return Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
    }

    return Image.asset(
      activePhoto?.assetPath ?? ProfilePhoto.fallback.assetPath!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.face_rounded, size: 46, color: Color(0xFF7042F5)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = compact ? 68.0 : 96.0;
    final editSize = compact ? 26.0 : 32.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFCE7EC),
                border: Border.all(
                  color: Colors.white,
                  width: compact ? 3 : 4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F7042F5),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipOval(child: _buildImage()),
            ),
          ),
          Positioned(
            right: -2,
            bottom: 2,
            child: GestureDetector(
              key: const Key('profile_edit_avatar_button'),
              onTap: onEditAvatar,
              child: Container(
                width: editSize,
                height: editSize,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF8B5CF6), Color(0xFF6D3FE0)],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: compact ? 2 : 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x387042F5),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.edit_rounded,
                  size: compact ? 13 : 15,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.label, this.compact = false});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: compact
            ? const EdgeInsets.fromLTRB(8, 4, 10, 4)
            : const EdgeInsets.fromLTRB(10, 6, 12, 6),
        decoration: BoxDecoration(
          color: const Color(0xFFEAE4FF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star_rounded,
              size: compact ? 13 : 15,
              color: const Color(0xFFF2B51B),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 11 : 12.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF5835D5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelProgress extends StatelessWidget {
  const _LevelProgress({required this.value, this.compact = false});

  final double value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: compact ? 7 : 9,
        backgroundColor: const Color(0xFFE9E2FF),
        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF7042F5)),
      ),
    );
  }
}
