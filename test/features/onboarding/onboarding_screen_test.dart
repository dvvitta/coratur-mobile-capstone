import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/core/widgets/structure_placeholder_page.dart';
import 'package:sketchoo/features/onboarding/screens/onboarding_screen.dart';

void main() {
  Widget harness() {
    return MaterialApp(
      home: const OnboardingScreen(),
      routes: {
        AppRoutes.login: (_) => const StructurePlaceholderPage(
          title: 'Login',
          routeName: AppRoutes.login,
        ),
      },
    );
  }

  testWidgets('halaman 1 menampilkan teks dan Lewati', (tester) async {
    await tester.pumpWidget(harness());

    expect(find.textContaining('Halo, Teman Kecil!'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
    expect(find.text('Selanjutnya'), findsOneWidget);
  });

  testWidgets('Selanjutnya membuka halaman 2, 3, lalu 4', (tester) async {
    await tester.pumpWidget(harness());

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yuk, Mulai dengan'), findsOneWidget);
    expect(find.text('2/4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Jelajahi dunia'), findsOneWidget);
    expect(find.text('3/4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gambar jadi cerita'), findsOneWidget);
    expect(find.text('4/4'), findsOneWidget);
  });

  testWidgets('Lewati di halaman 1 menuju login', (tester) async {
    await tester.pumpWidget(harness());

    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Lewati di halaman 2 menuju login', (tester) async {
    await tester.pumpWidget(harness());

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Lewati di halaman 3 menuju login', (tester) async {
    await tester.pumpWidget(harness());

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Selanjutnya di halaman terakhir menuju login', (tester) async {
    await tester.pumpWidget(harness());

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}
