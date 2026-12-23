import 'dart:io';

import 'package:sketchoo/features/sketch_to_story/models/cerita_model.dart';
import 'package:sketchoo/features/sketch_to_story/screens/cerita_screen.dart';
import 'package:sketchoo/features/sketch_to_story/screens/hasil_sketch_to_story_screen.dart';
import 'package:sketchoo/features/sketch_to_story/screens/memproses_gambar_screen.dart';
import 'package:sketchoo/features/sketch_to_story/screens/sketch_to_story_screen.dart';
import 'package:sketchoo/features/sketch_to_story/widgets/sketch_to_story_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void setSize(WidgetTester tester, Size size) {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
  }

  testWidgets('SketchToStoryScreen aman di tablet landscape dan HP diputar', (
    tester,
  ) async {
    setSize(tester, const Size(1024, 768));
    await tester.pumpWidget(const MaterialApp(home: SketchToStoryScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Mulai Sekarang'), findsOneWidget);
    expect(tester.takeException(), isNull);

    setSize(tester, const Size(915, 412));
    await tester.pumpWidget(const MaterialApp(home: SketchToStoryScreen()));
    await tester.pumpAndSettle();

    // HP landscape memakai dua kolom: ilustrasi kiri, pilihan di kanan.
    final heroPhone = tester.getRect(find.byType(SketchToStoryHero));
    final headingPhone = tester.getRect(
      find.text('Ubah Gambar jadi Cerita Seru!'),
    );
    expect(headingPhone.left, greaterThan(heroPhone.right));

    // Tombol mulai terlihat tanpa harus menggulir.
    final startPhone = tester.getRect(find.text('Mulai Sekarang'));
    expect(startPhone.bottom, lessThanOrEqualTo(412));
    expect(tester.takeException(), isNull);
  });

  testWidgets('MemprosesGambarScreen aman di landscape 1024x768', (
    tester,
  ) async {
    setSize(tester, const Size(1024, 768));
    await tester.pumpWidget(
      MaterialApp(home: MemprosesGambarScreen(imageFile: File(''))),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Tunggu sebentar...'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Selesaikan timer simulasi controller sebelum widget tree di-dispose.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('HasilSketchToStoryScreen aman di landscape 1024x768', (
    tester,
  ) async {
    setSize(tester, const Size(1024, 768));
    await tester.pumpWidget(
      MaterialApp(home: HasilSketchToStoryScreen(imageFile: File(''))),
    );
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Cerita berhasil dibuat!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CeritaScreen memakai 2 kolom di tablet dan vertikal di HP', (
    tester,
  ) async {
    final cerita = CeritaModel.mock();

    setSize(tester, const Size(1024, 768));
    await tester.pumpWidget(MaterialApp(home: CeritaScreen(cerita: cerita)));
    await tester.pump(const Duration(milliseconds: 300));

    final moral = tester.getRect(find.text('Pesan Moral'));
    final judul = tester.getRect(find.text(cerita.judul));
    expect(judul.left, greaterThan(moral.right));
    expect(tester.takeException(), isNull);

    // HP landscape juga memakai dua kolom.
    setSize(tester, const Size(915, 412));
    await tester.pumpWidget(MaterialApp(home: CeritaScreen(cerita: cerita)));
    await tester.pump(const Duration(milliseconds: 300));

    final moralPhone = tester.getRect(find.text('Pesan Moral'));
    final judulPhone = tester.getRect(find.text(cerita.judul));
    expect(judulPhone.left, greaterThan(moralPhone.right));
    expect(tester.takeException(), isNull);
  });
}
