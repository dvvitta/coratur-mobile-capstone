import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sketchoo/core/constants/asset_paths.dart';
import 'package:sketchoo/features/main/screens/main_navigation_shell.dart';
import 'package:sketchoo/features/profile/models/profile_photo.dart';

void main() {
  testWidgets(
    'animasi tab dan perpindahan smooth antar Home, History, dan Profile',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 917);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(const MaterialApp(home: MainNavigationShell()));
      await tester.pumpAndSettle();

      // 1. Awalnya di halaman Home
      expect(find.text('Halo, Arka!'), findsOneWidget);
      expect(find.text('Karya Hebatku'), findsNothing);

      // 2. Klik tab History di bottom nav
      await tester.tap(find.byKey(const Key('nav_history_button')));
      await tester.pump(); // mulai animasi
      await tester.pump(
        const Duration(milliseconds: 150),
      ); // pertengahan animasi meluncur
      await tester.pumpAndSettle(); // selesai animasi

      // Sudah di halaman History tanpa reload nav bar
      expect(find.text('Karya Hebatku'), findsOneWidget);
      expect(find.text('Matahari'), findsOneWidget);
      expect(find.text('Halo, Arka!'), findsNothing);

      // 3. Klik tab Home kembali
      await tester.tap(find.byKey(const Key('nav_home_button')));
      await tester.pumpAndSettle();

      // Kembali ke Home dengan animasi smooth
      expect(find.text('Halo, Arka!'), findsOneWidget);
    },
  );

  testWidgets(
    'foto profil di Home selaras dengan foto profil yang aktif',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 917);
      tester.view.devicePixelRatio = 1;

      final testPhoto = ProfilePhoto.builtIn(AssetPaths.avatarPanda);

      await tester.pumpWidget(
        MaterialApp(
          home: MainNavigationShell(
            profilePhoto: testPhoto,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cek bahwa avatar di Home menampilkan avatar panda
      final homeAvatarFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == AssetPaths.avatarPanda,
      );
      expect(homeAvatarFinder, findsOneWidget);
    },
  );
}
