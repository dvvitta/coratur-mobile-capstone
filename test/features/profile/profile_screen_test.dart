import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/features/profile/screens/profile_screen.dart';

void main() {
  testWidgets(
    'menampilkan header profil, info user, 3 kartu stat, pengaturan, dan keluar akun',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 1055);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
      await tester.pumpAndSettle();

      // 1. Header
      expect(find.text('Profilku'), findsOneWidget);
      expect(find.text('Arka'), findsOneWidget);
      expect(
        find.byKey(const Key('profile_edit_avatar_button')),
        findsOneWidget,
      );
      expect(find.text('Pelukis Cilik • Level 3'), findsOneWidget);
      expect(find.text('2 bintang lagi jadi Pelukis Hebat!'), findsOneWidget);

      // 2. Tiga Stat (Gambar, Bintang, Badge)
      expect(find.byKey(const Key('profile_stat_drawings')), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Gambar'), findsOneWidget);

      expect(find.byKey(const Key('profile_stat_stars')), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('Bintang'), findsOneWidget);

      expect(find.byKey(const Key('profile_stat_badges')), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Badge'), findsOneWidget);

      // 3. Pengaturan
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Suara'), findsOneWidget);
      expect(find.text('Musik'), findsOneWidget);
      expect(find.text('Kode Ruang Kelas'), findsOneWidget);
      expect(find.text('Bantuan'), findsOneWidget);

      // 4. Toggle switch Suara
      await tester.tap(find.byKey(const Key('profile_switch_sound')));
      await tester.pumpAndSettle();

      // 5. Tombol Keluar Akun
      expect(find.byKey(const Key('profile_logout_button')), findsOneWidget);
      expect(find.text('Keluar Akun'), findsOneWidget);
    },
  );

  testWidgets('tap keluar akun menampilkan dialog konfirmasi', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 1055);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          AppRoutes.login: (_) => const Scaffold(body: Text('Login Screen')),
        },
        home: const ProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_logout_button')));
    await tester.pumpAndSettle();

    expect(find.text('Keluar Akun?'), findsOneWidget);
    expect(
      find.text('Apakah kamu yakin ingin keluar dari akun ini?'),
      findsOneWidget,
    );
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Login Screen'), findsOneWidget);
  });

  testWidgets(
    'tap kode ruang kelas membuka bottom sheet dan input kode aktifkan tombol gabung',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 1055);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
      await tester.pumpAndSettle();

      // Tap setting 'Kode Ruang Kelas'
      await tester.tap(find.text('Kode Ruang Kelas'));
      await tester.pumpAndSettle();

      // Bottom sheet muncul
      expect(find.text('Masukkan Kode Kelas'), findsOneWidget);
      expect(find.text('Minta kode dari gurumu ya!'), findsOneWidget);
      expect(find.byKey(const Key('classroom_close_button')), findsOneWidget);
      expect(find.byKey(const Key('classroom_code_input')), findsOneWidget);
      expect(
        find.text(
          'Gurumu bisa melihat gambar dan bintangmu\nuntuk membantu belajarmu.',
        ),
        findsOneWidget,
      );
      expect(find.text('Gabung Kelas'), findsOneWidget);

      // 4 karakter: tombol belum aktif (wajib 6 karakter)
      await tester.enterText(
        find.byKey(const Key('classroom_code_input')),
        '35A7',
      );
      await tester.pumpAndSettle();
      expect(find.text('5'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);

      // Lengkapi 6 karakter (35A7B9) -> tombol aktif
      await tester.enterText(
        find.byKey(const Key('classroom_code_input')),
        '35A7B9',
      );
      await tester.pumpAndSettle();

      // Tap tombol gabung
      await tester.tap(find.byKey(const Key('classroom_join_button')));
      await tester.pumpAndSettle();

      // Sheet tertutup & item pengaturan berubah ke kartu kelas terhubung
      expect(find.text('Masukkan Kode Kelas'), findsNothing);
      expect(find.text('Terhubung ke Kelas 2A'), findsOneWidget);
      expect(find.text('Kelas 2A'), findsOneWidget);
      expect(find.text('Guru: Bu Asri'), findsOneWidget);
      expect(find.text('Terhubung'), findsOneWidget);
    },
  );

  testWidgets(
    'onJoinClassroom remote berhasil menghubungkan kelas dan guru aktual',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.physicalSize = const Size(412, 1055);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(
            onJoinClassroom: (code) async {
              expect(code, 'KELD03');
              return {
                'className': 'Kelas B1 (Bintang)',
                'teacherName': 'Guru: Bu Depitt',
              };
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kode Ruang Kelas'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('classroom_code_input')),
        'KELD03',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('classroom_join_button')));
      await tester.pumpAndSettle();

      expect(find.text('Masukkan Kode Kelas'), findsNothing);
      expect(find.text('Terhubung ke Kelas B1 (Bintang)'), findsOneWidget);
      expect(find.text('Kelas B1 (Bintang)'), findsOneWidget);
      expect(find.text('Guru: Bu Depitt'), findsOneWidget);
    },
  );

  testWidgets('tablet memakai layout landscape dua kolom', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile_landscape_layout')), findsOneWidget);
    expect(find.byKey(const Key('profile_portrait_layout')), findsNothing);

    // Pengaturan ada di kolom kanan, bukan di bawah kartu statistik.
    final pengaturan = tester.getRect(find.text('Pengaturan'));
    final arka = tester.getRect(find.text('Arka'));
    expect(pengaturan.left, greaterThan(arka.left + 200));

    // Kartu info dan statistik tetap tampil di kolom kiri.
    expect(find.byKey(const Key('profile_stat_drawings')), findsOneWidget);
    expect(find.byKey(const Key('profile_logout_button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ponsel landscape memakai layout landscape', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.devicePixelRatio = 1;

    for (final size in [const Size(915, 412), const Size(800, 360)]) {
      tester.view.physicalSize = size;

      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('profile_landscape_layout')),
        findsOneWidget,
        reason: '$size',
      );
      expect(
        find.byKey(const Key('profile_portrait_layout')),
        findsNothing,
        reason: '$size',
      );
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });

  testWidgets('popup kode kelas tampil sebagai dialog di tablet', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kode Ruang Kelas'));
    await tester.pumpAndSettle();

    expect(find.text('Masukkan Kode Kelas'), findsOneWidget);
    final sheet = tester.getRect(find.byKey(const Key('classroom_sheet_root')));
    // Dialog dibuat ramping di tengah layar, bukan bottom sheet selebar tablet.
    expect(sheet.width, lessThanOrEqualTo(520));
    expect(sheet.left, greaterThan(200));
    expect(tester.takeException(), isNull);
  });
}
