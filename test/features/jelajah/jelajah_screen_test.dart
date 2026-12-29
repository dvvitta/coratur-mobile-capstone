import 'package:sketchoo/features/jelajah/models/jelajah_models.dart';
import 'package:sketchoo/features/jelajah/screens/hitung_hewan_screen.dart';
import 'package:sketchoo/features/jelajah/screens/jelajah_screen.dart';
import 'package:sketchoo/features/jelajah/screens/jelajah_stage_level_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(Widget child) => MaterialApp(home: child);

  void setPhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('menampilkan header, subjudul, chip kategori, dan kartu', (
    tester,
  ) async {
    setPhoneSize(tester);
    await tester.pumpWidget(wrap(const JelajahScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Jelajah Cilik'), findsOneWidget);
    expect(
      find.text(
        'Yuk, jelajahi dunia baru lewat membaca, berhitung, dan banyak lagi!',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('jelajah_back_button')), findsOneWidget);
    expect(find.byKey(const Key('jelajah_pencil_asset')), findsOneWidget);

    expect(find.byKey(const Key('jelajah_chip_semua')), findsOneWidget);
    expect(find.byKey(const Key('jelajah_chip_membaca')), findsOneWidget);
    expect(find.byKey(const Key('jelajah_chip_berhitung')), findsOneWidget);
    expect(find.byKey(const Key('jelajah_chip_menggambar')), findsOneWidget);

    expect(find.byKey(const Key('jelajah_card_kenali-huruf')), findsOneWidget);
    expect(find.byKey(const Key('jelajah_card_hitung-hewan')), findsOneWidget);
    expect(find.text('Kenali Huruf'), findsOneWidget);
    expect(find.text('Hitung Hewan'), findsOneWidget);
    expect(find.byKey(const Key('jelajah_chip_bermain')), findsOneWidget);
    expect(find.byKey(const Key('jelajah_card_susun-gambar')), findsOneWidget);
    expect(find.textContaining('Tes Suara'), findsNothing);
  });

  testWidgets('filter kategori menyaring kartu', (tester) async {
    setPhoneSize(tester);
    await tester.pumpWidget(wrap(const JelajahScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('jelajah_chip_berhitung')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('jelajah_card_hitung-hewan')), findsOneWidget);
    expect(find.byKey(const Key('jelajah_card_kenali-huruf')), findsNothing);

    await tester.tap(find.byKey(const Key('jelajah_chip_semua')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('jelajah_card_kenali-huruf')), findsOneWidget);
  });

  testWidgets('kartu memakai thumbnail kustom saat aset tersedia', (
    tester,
  ) async {
    setPhoneSize(tester);
    await tester.pumpWidget(
      wrap(
        const JelajahScreen(
          items: [
            JelajahItem(
              id: 'kustom',
              title: 'Cerita Kustom',
              description: 'Deskripsi kustom.',
              category: JelajahCategory.membaca,
              levelLabel: 'Level 3 • Sulit',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cerita Kustom'), findsOneWidget);
    expect(find.text('Level 3 • Sulit'), findsOneWidget);
  });

  testWidgets('chip kategori dapat digeser horizontal', (tester) async {
    setPhoneSize(tester);
    await tester.pumpWidget(wrap(const JelajahScreen()));
    await tester.pumpAndSettle();

    final scrollable = find.byKey(const Key('jelajah_chip_scroll'));
    final before = tester.getTopLeft(
      find.byKey(const Key('jelajah_chip_semua')),
    );

    await tester.drag(scrollable, const Offset(-120, 0));
    await tester.pumpAndSettle();

    final after = tester.getTopLeft(
      find.byKey(const Key('jelajah_chip_semua')),
    );
    expect(after.dx, lessThan(before.dx));
  });

  testWidgets('kartu Hitung Hewan membuka peta stage lalu permainan', (tester) async {
    setPhoneSize(tester);
    await tester.pumpWidget(
      wrap(const JelajahScreen(initialCategory: JelajahCategory.berhitung)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('jelajah_card_hitung-hewan')));
    await tester.pumpAndSettle();

    expect(find.byType(JelajahStageLevelScreen), findsOneWidget);
    expect(find.text('Bebek di Kolam'), findsOneWidget);

    await tester.tap(find.byKey(const Key('jelajah_stage_start_button')));
    await tester.pumpAndSettle();

    expect(find.byType(HitungHewanScreen), findsOneWidget);
    expect(find.textContaining('Yuk, hitung ada berapa'), findsOneWidget);
  });

  testWidgets('HP landscape menampilkan grid compact tanpa tabrakan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(wrap(const JelajahScreen()));
    await tester.pumpAndSettle();

    final pencilRect = tester.getRect(
      find.byKey(const Key('jelajah_pencil_asset')),
    );
    final chipRect = tester.getRect(
      find.byKey(const Key('jelajah_chip_semua')),
    );
    expect(pencilRect.height, lessThan(110));
    expect(chipRect.top, greaterThanOrEqualTo(pencilRect.bottom - 12));

    final card1 = tester.getRect(
      find.byKey(const Key('jelajah_card_kenali-huruf')),
    );
    final card2 = tester.getRect(
      find.byKey(const Key('jelajah_card_hitung-hewan')),
    );
    expect(card2.left, greaterThan(card1.right));
    expect(tester.takeException(), isNull);
  });
}
