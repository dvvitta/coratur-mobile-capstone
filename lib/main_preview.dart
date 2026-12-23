/// Entry point khusus preview UI — JANGAN dipakai di production.
/// Jalankan dengan: flutter run -d macos -t lib/main_preview.dart
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/app_dependencies.dart';
import 'app/app_router.dart';
import 'core/constants/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/main/screens/main_navigation_shell.dart';
import 'features/sketch_to_story/models/cerita_model.dart';
import 'features/sketch_to_story/screens/memproses_gambar_preview_screen.dart';
import 'features/sketch_to_story/screens/upload_gambar_screen.dart';
import 'features/sketch_to_story/services/image_picker_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {}
  runApp(const _PreviewApp());
}

enum _DeviceKind { phone, tablet }

class _DevicePreset {
  const _DevicePreset({
    required this.id,
    required this.name,
    required this.portraitSize,
    required this.safePaddingPortrait,
    required this.cornerRadius,
    required this.devicePixelRatio,
    required this.kind,
    this.hasNotch = true,
  });

  final String id;
  final String name;
  final Size portraitSize;
  final EdgeInsets safePaddingPortrait;
  final double cornerRadius;
  final double devicePixelRatio;
  final _DeviceKind kind;
  final bool hasNotch;

  Size sizeFor(bool isLandscape) {
    if (!isLandscape) return portraitSize;
    return Size(portraitSize.height, portraitSize.width);
  }

  EdgeInsets paddingFor(bool isLandscape) {
    if (!isLandscape) return safePaddingPortrait;
    if (kind == _DeviceKind.tablet) {
      return EdgeInsets.only(
        top: safePaddingPortrait.top,
        bottom: safePaddingPortrait.bottom,
      );
    }
    // Landscape phone: notch on left/right, home indicator at bottom.
    final sideInset = safePaddingPortrait.top > 24 ? 44.0 : 0.0;
    return EdgeInsets.only(
      left: sideInset,
      right: sideInset,
      bottom: safePaddingPortrait.bottom > 0 ? 21.0 : 0.0,
    );
  }
}

const _devicePresets = <_DevicePreset>[
  _DevicePreset(
    id: 'iphone_se',
    name: 'HP Kecil (iPhone SE)',
    portraitSize: Size(375, 667),
    safePaddingPortrait: EdgeInsets.only(top: 20),
    cornerRadius: 16,
    devicePixelRatio: 2.0,
    kind: _DeviceKind.phone,
    hasNotch: false,
  ),
  _DevicePreset(
    id: 'iphone_15',
    name: 'HP Standar (390×844)',
    portraitSize: Size(390, 844),
    safePaddingPortrait: EdgeInsets.only(top: 54, bottom: 34),
    cornerRadius: 42,
    devicePixelRatio: 3.0,
    kind: _DeviceKind.phone,
  ),
  _DevicePreset(
    id: 'android_wide',
    name: 'HP Android (412×915)',
    portraitSize: Size(412, 915),
    safePaddingPortrait: EdgeInsets.only(top: 28, bottom: 16),
    cornerRadius: 32,
    devicePixelRatio: 2.625,
    kind: _DeviceKind.phone,
  ),
  _DevicePreset(
    id: 'iphone_15_pro_max',
    name: 'HP Besar (430×932)',
    portraitSize: Size(430, 932),
    safePaddingPortrait: EdgeInsets.only(top: 59, bottom: 34),
    cornerRadius: 46,
    devicePixelRatio: 3.0,
    kind: _DeviceKind.phone,
  ),
  _DevicePreset(
    id: 'ipad_mini',
    name: 'Tablet (768×1024)',
    portraitSize: Size(768, 1024),
    safePaddingPortrait: EdgeInsets.only(top: 24, bottom: 20),
    cornerRadius: 24,
    devicePixelRatio: 2.0,
    kind: _DeviceKind.tablet,
    hasNotch: false,
  ),
  _DevicePreset(
    id: 'ipad_pro_11',
    name: 'Tablet Besar (834×1194)',
    portraitSize: Size(834, 1194),
    safePaddingPortrait: EdgeInsets.only(top: 24, bottom: 20),
    cornerRadius: 24,
    devicePixelRatio: 2.0,
    kind: _DeviceKind.tablet,
    hasNotch: false,
  ),
];

class _RouteEntry {
  const _RouteEntry({
    required this.group,
    required this.label,
    required this.route,
    this.arguments,
  });

  final String group;
  final String label;
  final String route;
  final Object? arguments;
}

final _routeEntries = <_RouteEntry>[
  // Utama
  const _RouteEntry(group: 'Utama', label: 'Home', route: AppRoutes.home),
  const _RouteEntry(group: 'Utama', label: 'Misi', route: AppRoutes.missions),
  const _RouteEntry(
    group: 'Utama',
    label: 'Leaderboard',
    route: AppRoutes.leaderboard,
  ),
  const _RouteEntry(group: 'Utama', label: 'Riwayat', route: AppRoutes.history),
  const _RouteEntry(group: 'Utama', label: 'Profil', route: AppRoutes.profile),
  // Onboarding & Auth
  const _RouteEntry(
    group: 'Auth & Awal',
    label: 'Splash',
    route: AppRoutes.splash,
  ),
  const _RouteEntry(
    group: 'Auth & Awal',
    label: 'Onboarding',
    route: AppRoutes.onboarding,
  ),
  const _RouteEntry(
    group: 'Auth & Awal',
    label: 'Login',
    route: AppRoutes.login,
  ),
  const _RouteEntry(
    group: 'Auth & Awal',
    label: 'Register',
    route: AppRoutes.register,
  ),
  const _RouteEntry(
    group: 'Auth & Awal',
    label: 'Lupa Password',
    route: AppRoutes.forgotPassword,
  ),
  const _RouteEntry(
    group: 'Auth & Awal',
    label: 'Verifikasi Email',
    route: AppRoutes.verifyEmail,
    arguments: 'arka@sketchoo.id',
  ),
  const _RouteEntry(
    group: 'Auth & Awal',
    label: 'Verifikasi Kode Reset',
    route: AppRoutes.verifyResetCode,
    arguments: 'arka@sketchoo.id',
  ),
  // Sketch Challenge
  const _RouteEntry(
    group: 'Sketch Challenge',
    label: 'Pilih Level',
    route: AppRoutes.sketchChallengeLevels,
  ),
  const _RouteEntry(
    group: 'Sketch Challenge',
    label: 'Kanvas Gambar',
    route: AppRoutes.sketchChallenge,
  ),
  const _RouteEntry(
    group: 'Sketch Challenge',
    label: 'Hasil Sketch',
    route: AppRoutes.previewSketchResult,
  ),
  // Sketch to Story
  const _RouteEntry(
    group: 'Sketch to Story',
    label: 'Beranda Cerita',
    route: AppRoutes.sketchToStory,
  ),
  const _RouteEntry(
    group: 'Sketch to Story',
    label: 'Kanvas Cerita',
    route: AppRoutes.canvasSketchToStory,
  ),
  const _RouteEntry(
    group: 'Sketch to Story',
    label: 'Upload Gambar',
    route: AppRoutes.uploadGambar,
  ),
  _RouteEntry(
    group: 'Sketch to Story',
    label: 'Memproses Gambar',
    route: AppRoutes.memprosesGambar,
    arguments: File(''),
  ),
  _RouteEntry(
    group: 'Sketch to Story',
    label: 'Hasil Cerita',
    route: AppRoutes.hasilSketchToStory,
    arguments: CeritaModel.mock(),
  ),
  _RouteEntry(
    group: 'Sketch to Story',
    label: 'Baca Cerita',
    route: AppRoutes.ceritaSketchToStory,
    arguments: CeritaModel.mock(),
  ),
  // Jelajah Cilik
  const _RouteEntry(
    group: 'Jelajah Cilik',
    label: 'Menu Jelajah',
    route: AppRoutes.jelajahCilik,
  ),
  const _RouteEntry(
    group: 'Jelajah Cilik',
    label: 'Hitung Hewan',
    route: AppRoutes.hitungHewan,
  ),
  const _RouteEntry(
    group: 'Jelajah Cilik',
    label: 'Kenali Huruf',
    route: AppRoutes.kenaliHuruf,
  ),
  const _RouteEntry(
    group: 'Jelajah Cilik',
    label: 'Debug TTS Voice',
    route: AppRoutes.ttsVoiceDebug,
  ),
  // Lainnya
  const _RouteEntry(
    group: 'Lainnya',
    label: 'Notifikasi',
    route: AppRoutes.notifications,
  ),
  const _RouteEntry(
    group: 'Lainnya',
    label: 'Koleksi Lencana',
    route: AppRoutes.badges,
  ),
  const _RouteEntry(group: 'Lainnya', label: 'Bantuan', route: AppRoutes.help),
  const _RouteEntry(
    group: 'Lainnya',
    label: 'Area Guru',
    route: AppRoutes.teacher,
  ),
];

class _PreviewApp extends StatefulWidget {
  const _PreviewApp();

  @override
  State<_PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<_PreviewApp> {
  int _deviceIndex = 1; // HP Standar (390x844)
  bool _isLandscape = true;
  bool _showDeviceFrame = true;
  bool _showSafeAreaOverlay = false;
  double _textScale = 1.0;
  _RouteEntry _currentEntry = _routeEntries.first;
  int _navigatorRevision = 0;

  late final AppDependencies _dependencies;
  late final AppRouter _router;
  GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _dependencies = AppDependencies.mock();
    _router = AppRouter(dependencies: _dependencies);

    final params = Uri.base.queryParameters;
    final deviceId = params['device'];
    if (deviceId != null) {
      final index = _devicePresets.indexWhere(
        (preset) => preset.id == deviceId,
      );
      if (index >= 0) _deviceIndex = index;
    }
    if (params['orientation'] == 'portrait') {
      _isLandscape = false;
    } else if (params['orientation'] == 'landscape') {
      _isLandscape = true;
    }
    if (params['frame'] == '0') _showDeviceFrame = false;

    final route = params['route'];
    if (route != null) {
      for (final entry in _routeEntries) {
        if (entry.route == route) {
          _currentEntry = entry;
          break;
        }
      }
    }
  }

  void _openEntry(_RouteEntry entry) {
    setState(() {
      _currentEntry = entry;
      _navigatorKey = GlobalKey<NavigatorState>();
      _navigatorRevision++;
    });
  }

  void _restartCurrentRoute() {
    _openEntry(_currentEntry);
  }

  void _popRoute() {
    final nav = _navigatorKey.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final device = _devicePresets[_deviceIndex];
    final targetSize = device.sizeFor(_isLandscape);
    final safePadding = _showDeviceFrame
        ? device.paddingFor(_isLandscape)
        : EdgeInsets.zero;

    return MaterialApp(
      title: 'Device Preview — SKETCHOO',
      debugShowCheckedModeBanner: false,
      locale: const Locale('id'),
      theme: AppTheme.light(),
      home: Scaffold(
        backgroundColor: const Color(0xFF141520),
        body: Column(
          children: [
            _PreviewToolbar(
              devices: _devicePresets,
              selectedDeviceIndex: _deviceIndex,
              isLandscape: _isLandscape,
              showDeviceFrame: _showDeviceFrame,
              showSafeAreaOverlay: _showSafeAreaOverlay,
              textScale: _textScale,
              routeEntries: _routeEntries,
              currentEntry: _currentEntry,
              targetSize: targetSize,
              onSelectDevice: (index) => setState(() => _deviceIndex = index),
              onToggleOrientation: () =>
                  setState(() => _isLandscape = !_isLandscape),
              onToggleFrame: () =>
                  setState(() => _showDeviceFrame = !_showDeviceFrame),
              onToggleSafeArea: () =>
                  setState(() => _showSafeAreaOverlay = !_showSafeAreaOverlay),
              onCycleTextScale: () {
                setState(() {
                  if (_textScale == 1.0) {
                    _textScale = 1.15;
                  } else if (_textScale == 1.15) {
                    _textScale = 1.3;
                  } else {
                    _textScale = 1.0;
                  }
                });
              },
              onSelectRoute: _openEntry,
              onBack: _popRoute,
              onRestart: _restartCurrentRoute,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bezelPad = _showDeviceFrame ? 28.0 : 0.0;
                  final totalW = targetSize.width + bezelPad;
                  final totalH = targetSize.height + bezelPad;
                  final availW = math.max(100.0, constraints.maxWidth - 32);
                  final availH = math.max(100.0, constraints.maxHeight - 24);
                  final scale = math.min(
                    1.0,
                    math.min(availW / totalW, availH / totalH),
                  );

                  return Center(
                    child: SizedBox(
                      width: totalW * scale,
                      height: totalH * scale,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: _DeviceShell(
                          device: device,
                          isLandscape: _isLandscape,
                          showFrame: _showDeviceFrame,
                          showSafeAreaOverlay: _showSafeAreaOverlay,
                          targetSize: targetSize,
                          safePadding: safePadding,
                          child: MediaQuery(
                            data: MediaQueryData(
                              size: targetSize,
                              devicePixelRatio: device.devicePixelRatio,
                              padding: safePadding,
                              viewPadding: safePadding,
                              textScaler: TextScaler.linear(_textScale),
                            ),
                            child: KeyedSubtree(
                              key: ValueKey(
                                '${_currentEntry.route}_$_navigatorRevision',
                              ),
                              child: Navigator(
                                key: _navigatorKey,
                                initialRoute: _currentEntry.route,
                                onGenerateInitialRoutes: (nav, initialRoute) {
                                  return [
                                    _buildRoute(
                                      RouteSettings(
                                        name: initialRoute,
                                        arguments: _currentEntry.arguments,
                                      ),
                                    ),
                                  ];
                                },
                                onGenerateRoute: _buildRoute,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Route<dynamic> _buildRoute(RouteSettings settings) {
    if (settings.name == AppRoutes.uploadGambar) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            UploadGambarScreen(pickerService: _PreviewImagePickerService()),
      );
    }

    if (settings.name == AppRoutes.memprosesGambar &&
        settings.arguments == null) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const MemprosesGambarPreviewScreen(),
      );
    }

    final routes = _router.routes;
    final builder =
        routes[settings.name] ??
        (_) => const MainNavigationShell(userName: 'Arka');
    return MaterialPageRoute<void>(settings: settings, builder: builder);
  }
}

class _PreviewImagePickerService extends ImagePickerService {
  @override
  Future<ImagePickResult> pickFromCamera() async {
    return _sampleAsset(
      'assets/images/butterfly_guide.png',
      'preview_camera_sketch.png',
    );
  }

  @override
  Future<ImagePickResult> pickFromGallery() async {
    final result = await super.pickFromGallery();
    if (result is ImagePickSuccess || result is ImagePickCancelled) {
      return result;
    }
    return _sampleAsset(
      'assets/images/MATAHARI.jpg',
      'preview_gallery_sketch.jpg',
    );
  }

  Future<ImagePickResult> _sampleAsset(
    String assetPath,
    String tempFileName,
  ) async {
    try {
      final data = await rootBundle.load(assetPath);
      final file = File('${Directory.systemTemp.path}/$tempFileName');
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
      return ImagePickSuccess(file);
    } catch (e) {
      return ImagePickError(e.toString());
    }
  }
}

class _PreviewToolbar extends StatelessWidget {
  const _PreviewToolbar({
    required this.devices,
    required this.selectedDeviceIndex,
    required this.isLandscape,
    required this.showDeviceFrame,
    required this.showSafeAreaOverlay,
    required this.textScale,
    required this.routeEntries,
    required this.currentEntry,
    required this.targetSize,
    required this.onSelectDevice,
    required this.onToggleOrientation,
    required this.onToggleFrame,
    required this.onToggleSafeArea,
    required this.onCycleTextScale,
    required this.onSelectRoute,
    required this.onBack,
    required this.onRestart,
  });

  final List<_DevicePreset> devices;
  final int selectedDeviceIndex;
  final bool isLandscape;
  final bool showDeviceFrame;
  final bool showSafeAreaOverlay;
  final double textScale;
  final List<_RouteEntry> routeEntries;
  final _RouteEntry currentEntry;
  final Size targetSize;
  final ValueChanged<int> onSelectDevice;
  final VoidCallback onToggleOrientation;
  final VoidCallback onToggleFrame;
  final VoidCallback onToggleSafeArea;
  final VoidCallback onCycleTextScale;
  final ValueChanged<_RouteEntry> onSelectRoute;
  final VoidCallback onBack;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF1F2233),
        border: Border(bottom: BorderSide(color: Color(0xFF2E334D))),
      ),
      child: SafeArea(
        bottom: false,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _ToolbarDropdown<int>(
                  icon: Icons.devices_rounded,
                  value: selectedDeviceIndex,
                  items: [
                    for (var i = 0; i < devices.length; i++)
                      DropdownMenuItem(value: i, child: Text(devices[i].name)),
                  ],
                  onChanged: (v) {
                    if (v != null) onSelectDevice(v);
                  },
                ),
                _ToolbarButton(
                  icon: Icons.screen_rotation_rounded,
                  label: isLandscape ? 'Landscape' : 'Portrait',
                  active: isLandscape,
                  onTap: onToggleOrientation,
                ),
                _ToolbarButton(
                  icon: Icons.smartphone_rounded,
                  label: 'Frame',
                  active: showDeviceFrame,
                  onTap: onToggleFrame,
                ),
                _ToolbarButton(
                  icon: Icons.layers_outlined,
                  label: 'SafeArea',
                  active: showSafeAreaOverlay,
                  onTap: onToggleSafeArea,
                ),
                _ToolbarButton(
                  icon: Icons.text_fields_rounded,
                  label:
                      '${textScale.toStringAsFixed(textScale == 1.0 ? 0 : 2)}x',
                  active: textScale != 1.0,
                  onTap: onCycleTextScale,
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _ToolbarDropdown<_RouteEntry>(
                  icon: Icons.route_rounded,
                  value: currentEntry,
                  items: [
                    for (final entry in routeEntries)
                      DropdownMenuItem(
                        value: entry,
                        child: Text('${entry.group} • ${entry.label}'),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) onSelectRoute(v);
                  },
                ),
                _ToolbarButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onTap: onBack,
                ),
                _ToolbarButton(
                  icon: Icons.refresh_rounded,
                  label: 'Reset',
                  onTap: onRestart,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2F47),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${targetSize.width.toInt()}×${targetSize.height.toInt()}',
                    style: const TextStyle(
                      color: Color(0xFFA5B4FC),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolbarDropdown<T> extends StatelessWidget {
  const _ToolbarDropdown({
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final IconData icon;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2F47),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF3C4263)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFFC7D2FE)),
          const SizedBox(width: 6),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              dropdownColor: const Color(0xFF25293D),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
              iconEnabledColor: const Color(0xFFC7D2FE),
              isDense: true,
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final bg = active ? const Color(0xFF4F46E5) : const Color(0xFF2A2F47);
    final border = active ? const Color(0xFF818CF8) : const Color(0xFF3C4263);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceShell extends StatelessWidget {
  const _DeviceShell({
    required this.device,
    required this.isLandscape,
    required this.showFrame,
    required this.showSafeAreaOverlay,
    required this.targetSize,
    required this.safePadding,
    required this.child,
  });

  final _DevicePreset device;
  final bool isLandscape;
  final bool showFrame;
  final bool showSafeAreaOverlay;
  final Size targetSize;
  final EdgeInsets safePadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = SizedBox(
      width: targetSize.width,
      height: targetSize.height,
      child: Stack(
        children: [
          Positioned.fill(child: child),
          if (showSafeAreaOverlay)
            Positioned.fill(
              child: IgnorePointer(
                child: _SafeAreaOverlay(padding: safePadding),
              ),
            ),
          if (showFrame && device.hasNotch)
            _DeviceNotchOverlay(isLandscape: isLandscape, kind: device.kind),
          if (showFrame && safePadding.bottom > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 6,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    width: isLandscape ? 140 : 120,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.32),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (!showFrame) {
      return DecoratedBox(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: screen,
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0C0D12),
        borderRadius: BorderRadius.circular(device.cornerRadius + 10),
        border: Border.all(color: const Color(0xFF34384E), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black87,
            blurRadius: 32,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(device.cornerRadius),
        child: screen,
      ),
    );
  }
}

class _DeviceNotchOverlay extends StatelessWidget {
  const _DeviceNotchOverlay({required this.isLandscape, required this.kind});

  final bool isLandscape;
  final _DeviceKind kind;

  @override
  Widget build(BuildContext context) {
    if (kind == _DeviceKind.tablet) return const SizedBox.shrink();

    if (!isLandscape) {
      return Positioned(
        top: 10,
        left: 0,
        right: 0,
        child: IgnorePointer(
          child: Center(
            child: Container(
              width: 104,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
      );
    }

    return Positioned(
      left: 10,
      top: 0,
      bottom: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            width: 26,
            height: 104,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ),
    );
  }
}

class _SafeAreaOverlay extends StatelessWidget {
  const _SafeAreaOverlay({required this.padding});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tint = const Color(0xFFEF4444).withValues(alpha: 0.22);
    return Stack(
      children: [
        if (padding.top > 0)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: padding.top,
            child: ColoredBox(color: tint),
          ),
        if (padding.bottom > 0)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: padding.bottom,
            child: ColoredBox(color: tint),
          ),
        if (padding.left > 0)
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: padding.left,
            child: ColoredBox(color: tint),
          ),
        if (padding.right > 0)
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: padding.right,
            child: ColoredBox(color: tint),
          ),
      ],
    );
  }
}
