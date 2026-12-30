import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/responsive/app_layout_mode.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/services/background_music.dart';
import '../../../core/services/sfx_service.dart';
import '../../badges/repositories/badge_repository.dart';
import '../../badges/screens/badge_collection_screen.dart';
import '../../home/widgets/home_background.dart';
import '../layouts/profile_landscape_layout.dart';
import '../layouts/profile_portrait_layout.dart';
import '../models/profile_layout_data.dart';
import '../models/profile_photo.dart';
import '../models/progress_summary.dart';
import '../repositories/progress_repository.dart';
import '../services/profile_photo_service.dart';
import '../widgets/account_form_sheet.dart';
import '../widgets/change_profile_photo_sheet.dart';
import '../widgets/classroom_code_sheet.dart';
import '../../../core/widgets/curator_bottom_nav.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.userName = 'Arka',
    this.userLevelTitle,
    this.userLevelProgress,
    this.remainingStarsText,
    this.totalDrawings,
    this.totalStars,
    this.streakDays,
    this.totalBadges,
    this.isEmbedded = false,
    this.onLogout,
    this.profilePhotoService,
    this.onJoinClassroom,
    this.onChangeName,
    this.onChangePassword,
    this.initialJoinedClassName,
    this.initialJoinedTeacherName,
    this.profilePhoto,
    this.onProfilePhotoChanged,
    this.progressRepository,
    this.badgeRepository = const MockBadgeRepository(),
  });

  final String userName;
  final String? userLevelTitle;
  final double? userLevelProgress;
  final String? remainingStarsText;
  final int? totalDrawings;
  final int? totalStars;
  final int? streakDays;
  final int? totalBadges;
  final bool isEmbedded;

  /// Dipanggil saat pengguna keluar, untuk membersihkan sesi (token) di memori.
  final VoidCallback? onLogout;

  /// Dapat di-inject pada test; default memakai penyimpanan lokal.
  final ProfilePhotoService? profilePhotoService;

  /// Callback remote untuk menghubungkan siswa ke kelas dengan kode 6 karakter.
  final Future<Map<String, String>?> Function(String code)? onJoinClassroom;

  /// Menyimpan nama baru; null menyembunyikan tombolnya.
  final Future<void> Function(String name)? onChangeName;

  /// Mengganti password akun; null menyembunyikan menunya.
  final Future<void> Function(String current, String next)? onChangePassword;

  final String? initialJoinedClassName;
  final String? initialJoinedTeacherName;

  /// Foto profil aktif yang disinkronkan dengan Home dan Session.
  final ProfilePhoto? profilePhoto;

  /// Notifikasi saat foto profil berhasil diubah.
  final ValueChanged<ProfilePhoto>? onProfilePhotoChanged;

  /// Repository opsional untuk memuat statistik progres dari backend.
  final ProgressRepository? progressRepository;

  /// Sumber koleksi badge; default berisi data contoh untuk pratinjau.
  final BadgeRepository badgeRepository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _joinedClassName;
  String? _joinedTeacherName;
  late final ProfilePhotoService _photoService;
  ProfilePhoto? _profilePhoto;
  ProgressSummary? _summary;
  bool _loadingSummary = false;

  @override
  void initState() {
    super.initState();
    _joinedClassName = widget.initialJoinedClassName;
    _joinedTeacherName = widget.initialJoinedTeacherName;
    _photoService = widget.profilePhotoService ?? ProfilePhotoService();
    _profilePhoto = widget.profilePhoto;
    if (_profilePhoto == null) {
      _loadProfilePhoto();
    }
    if (widget.progressRepository != null) {
      _loadProgressSummary();
    }
  }

  Future<void> _loadProgressSummary() async {
    if (_summary == null) setState(() => _loadingSummary = true);
    try {
      final summary = await widget.progressRepository!.fetchSummary();
      if (!mounted) return;
      setState(() => _summary = summary);
    } on Object {
      // Abaikan kegagalan ringan; tetap tampilkan nilai default sesi.
    } finally {
      if (mounted) setState(() => _loadingSummary = false);
    }
  }

  @override
  void didUpdateWidget(ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profilePhoto != null &&
        widget.profilePhoto != oldWidget.profilePhoto) {
      _profilePhoto = widget.profilePhoto;
    }
    if (widget.initialJoinedClassName != null &&
        widget.initialJoinedClassName != oldWidget.initialJoinedClassName) {
      _joinedClassName = widget.initialJoinedClassName;
      _joinedTeacherName = widget.initialJoinedTeacherName;
    }
  }

  Future<void> _loadProfilePhoto() async {
    final photo = await _photoService.load();
    if (!mounted || photo == null) return;
    setState(() => _profilePhoto = photo);
  }

  Future<void> _onChangeProfilePhoto() async {
    final currentPhoto = _profilePhoto;
    final photo = await showChangeProfilePhotoSheet(
      context,
      service: _photoService,
      // Foto custom tidak punya assetPath; default memakai avatar fallback.
      currentAssetPath: currentPhoto != null && currentPhoto.isCustom
          ? null
          : currentPhoto?.assetPath ?? ProfilePhoto.fallback.assetPath,
    );
    if (!mounted || photo == null) return;
    setState(() => _profilePhoto = photo);
    widget.onProfilePhotoChanged?.call(photo);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui'),
          backgroundColor: Color(0xFF6C42F5),
        ),
      );
  }

  bool get _isDefaultMock =>
      widget.userName == 'Arka' && widget.progressRepository == null;

  String get _levelTitle =>
      widget.userLevelTitle ??
      _summary?.levelTitle ??
      (_isDefaultMock ? 'Pelukis Cilik • Level 3' : 'Pelukis Pemula • Level 1');

  double get _levelProgress =>
      widget.userLevelProgress ??
      _summary?.levelProgress ??
      (_isDefaultMock ? 0.6 : 0.0);

  String get _remainingText =>
      widget.remainingStarsText ??
      (_summary != null
          ? '${_summary!.remainingPointsForNextLevel} bintang lagi untuk naik level!'
          : (_isDefaultMock
                ? '2 bintang lagi jadi Pelukis Hebat!'
                : 'Kumpulkan 5 bintang untuk naik level!'));

  int get _drawings =>
      widget.totalDrawings ??
      _summary?.totalDrawings ??
      (_isDefaultMock ? 4 : 0);
  int get _stars =>
      widget.totalStars ??
      _summary?.totalPoints ??
      (_isDefaultMock ? 8 : 0);
  int get _badges =>
      widget.totalBadges ??
      _summary?.unlockedBadgeCount ??
      (_isDefaultMock ? 1 : 0);

  void _onToggleSound(bool value) {
    setState(() => unawaited(SfxService.instance.setEnabled(value)));
  }

  void _onToggleMusic(bool value) {
    setState(() => unawaited(BackgroundMusic.setEnabled(value)));
  }

  Future<void> _onOpenClassroomCode() async {
    final result = await showClassroomCodeSheet(context);

    if (result != null && mounted) {
      if (widget.onJoinClassroom != null) {
        try {
          final res = await widget.onJoinClassroom!(result);
          if (!mounted) return;
          if (res != null) {
            setState(() {
              _joinedClassName = res['className'] ?? 'Kelas';
              _joinedTeacherName = res['teacherName'] ?? 'Guru Kelas';
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Terhubung ke $_joinedClassName'),
                backgroundColor: const Color(0xFF6C42F5),
              ),
            );
          }
        } on AppFailure catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message),
              backgroundColor: const Color(0xFFE53935),
            ),
          );
        } catch (_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal menghubungkan ke kelas. Coba lagi.'),
              backgroundColor: Color(0xFFE53935),
            ),
          );
        }
      } else {
        // ponytail: fallback lokal saat tidak ada remote handler yang diinjeksi.
        setState(() {
          _joinedClassName = 'Kelas 2A';
          _joinedTeacherName = 'Guru: Bu Asri';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terhubung ke $_joinedClassName'),
            backgroundColor: const Color(0xFF6C42F5),
          ),
        );
      }
    }
  }

  Future<void> _onEditName() async {
    final saved = await showEditNameSheet(
      context,
      currentName: widget.userName,
      onSubmit: widget.onChangeName!,
    );
    if (saved) _showSaved('Nama berhasil diganti');
  }

  Future<void> _onChangePassword() async {
    final saved = await showChangePasswordSheet(
      context,
      onSubmit: widget.onChangePassword!,
    );
    if (saved) _showSaved('Password berhasil diganti');
  }

  void _showSaved(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFF6C42F5),
        ),
      );
  }

  void _onOpenHelp() {
    Navigator.of(context).pushNamed(AppRoutes.help);
  }

  void _onLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Keluar Akun?',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E1B4B),
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun ini?',
            style: TextStyle(fontSize: 14, color: Color(0xFF6B558B)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                widget.onLogout?.call();
                Navigator.of(context)
                    .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF5E5E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: HomeBackground.baseColor,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: HomeBackground.baseColor,
        extendBody: !widget.isEmbedded,
        bottomNavigationBar: widget.isEmbedded
            ? null
            : CuratorBottomNav(
                selectedIndex: NavIndex.profile,
                onDestinationSelected: (index) =>
                    CuratorBottomNav.navigateTo(context, index),
              ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final data = ProfileLayoutData(
              userName: widget.userName,
              levelTitle: _levelTitle,
              levelProgress: _levelProgress,
              remainingText: _remainingText,
              photo: _profilePhoto,
              drawings: _drawings,
              stars: _stars,
              badges: _badges,
              joinedClassName: _joinedClassName,
              joinedTeacherName: _joinedTeacherName,
              isSoundEnabled: SfxService.instance.enabled,
              isMusicEnabled: BackgroundMusic.enabled,
              isEmbedded: widget.isEmbedded,
              isLoadingStats: _loadingSummary,
            );
            final actions = ProfileLayoutActions(
              onEditAvatar: _onChangeProfilePhoto,
              onBadgesTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BadgeCollectionScreen(
                      repository: widget.badgeRepository,
                    ),
                  ),
                );
                if (mounted && widget.progressRepository != null) {
                  await _loadProgressSummary();
                }
              },
              onToggleSound: _onToggleSound,
              onToggleMusic: _onToggleMusic,
              onOpenClassroomCode: _onOpenClassroomCode,
              onJoinedClassroomTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Detail $_joinedClassName ($_joinedTeacherName)',
                    ),
                    backgroundColor: const Color(0xFF6C42F5),
                  ),
                );
              },
              onOpenHelp: _onOpenHelp,
              onLogout: _onLogout,
              onEditName: widget.onChangeName == null ? null : _onEditName,
              onChangePassword: widget.onChangePassword == null
                  ? null
                  : _onChangePassword,
            );

            final layoutMode = resolveAppLayoutMode(constraints.biggest);
            if (layoutMode.isLandscape) {
              return ProfileLandscapeLayout(
                data: data,
                actions: actions,
                compact: layoutMode == AppLayoutMode.phoneLandscape,
              );
            }
            return ProfilePortraitLayout(data: data, actions: actions);
          },
        ),
      ),
    );
  }
}
