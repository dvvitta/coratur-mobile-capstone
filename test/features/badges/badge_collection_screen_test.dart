import 'package:sketchoo/features/badges/repositories/badge_repository.dart';
import 'package:sketchoo/features/badges/screens/badge_collection_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget harness() => const MaterialApp(
    home: BadgeCollectionScreen(repository: MockBadgeRepository()),
  );

  testWidgets('tablet landscape mengalir ke bawah tanpa kolom kiri-kanan', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('badge_landscape_layout')), findsOneWidget);
    expect(find.text('Koleksi Badge'), findsOneWidget);
    expect(find.text('Badge\nDidapatkan'), findsOneWidget);
    expect(find.text('Total\nBadge'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Pelukis Hebat'), findsOneWidget);
    expect(find.text('Si Jago Cerita'), findsOneWidget);
    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HP portrait tetap memakai daftar yang bisa discroll', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(412, 891);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('badge_landscape_layout')), findsNothing);
    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.text('Koleksi Badge'), findsOneWidget);
  });
}
