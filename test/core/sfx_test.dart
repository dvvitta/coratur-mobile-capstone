import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sketchoo/core/services/sfx_service.dart';
import 'package:sketchoo/core/widgets/sfx_widgets.dart';
import 'package:sketchoo/features/jelajah/widgets/kenali_huruf_success_popup.dart';
import 'package:sketchoo/features/profile/screens/profile_screen.dart';

class _FakeOutput implements SfxOutput {
  final played = <Sfx>[];
  final stopped = <Sfx>[];

  @override
  Future<void> load() async {}
  @override
  Future<void> play(Sfx sfx) async => played.add(sfx);
  @override
  Future<void> stop(Sfx sfx) async => stopped.add(sfx);
}

void main() {
  late _FakeOutput output;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    output = _FakeOutput();
    SfxService.instance = SfxService(output: output);
    await SfxService.instance.initialize();
  });

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      builder: (context, page) => TapSoundScope(child: page!),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  test('semua file suara tersedia', () {
    for (final sfx in Sfx.values) {
      expect(File('assets/${sfx.asset}').existsSync(), isTrue, reason: '$sfx');
    }
  });

  testWidgets('tombol, InkWell, dan GestureDetector berbunyi klik', (
    tester,
  ) async {
    await pump(
      tester,
      Column(
        children: [
          FilledButton(onPressed: () {}, child: const Text('tombol')),
          IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
          InkWell(onTap: () {}, child: const Text('ink')),
          GestureDetector(onTap: () {}, child: const Text('gesture')),
        ],
      ),
    );
    await tester.tap(find.text('tombol'));
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.text('ink'));
    await tester.tap(find.text('gesture'));
    await tester.pumpAndSettle();
    expect(output.played, List.filled(4, Sfx.tap));
  });

  testWidgets('tombol nonaktif, teks, dan geseran tetap sunyi', (tester) async {
    await pump(
      tester,
      Column(
        children: [
          const FilledButton(onPressed: null, child: Text('mati')),
          const Text('teks'),
          GestureDetector(onPanUpdate: (_) {}, child: const Text('kanvas')),
          GestureDetector(onTap: () {}, child: const Text('geser')),
        ],
      ),
    );
    await tester.tap(find.text('mati'));
    await tester.tap(find.text('teks'));
    await tester.tap(find.text('kanvas'));
    await tester.drag(find.text('geser'), const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(output.played, isEmpty);
  });

  testWidgets('suara khusus menggantikan klik', (tester) async {
    await pump(
      tester,
      GestureDetector(
        onTap: () => SfxService.instance.play(Sfx.locked),
        child: const Text('terkunci'),
      ),
    );
    await tester.tap(find.text('terkunci'));
    await tester.pumpAndSettle();
    expect(output.played, [Sfx.locked]);
  });

  testWidgets('popup memutar fanfare sekali saja', (tester) async {
    final popup = KenaliHurufSuccessPopup(scale: 1, onContinue: () {});
    await pump(tester, popup);
    await pump(tester, popup);
    await tester.pumpAndSettle();
    expect(output.played, [Sfx.success]);
  });

  test('fanfare baru menghentikan yang lama', () {
    SfxService.instance
      ..play(Sfx.success)
      ..play(Sfx.badge);
    expect(output.stopped, [Sfx.success]);
  });

  testWidgets('sakelar Suara di Profil mematikan dan tersimpan', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, page) => TapSoundScope(child: page!),
        home: const ProfileScreen(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final toggle = find.byKey(const Key('profile_switch_sound'));
    await tester.ensureVisible(toggle);
    await tester.pump();
    await tester.tap(toggle);
    await tester.pump(const Duration(seconds: 1));

    SfxService.instance.play(Sfx.badge);
    expect(output.played, isEmpty);

    final restarted = SfxService(output: output);
    await restarted.initialize();
    expect(restarted.enabled, isFalse);
  });
}
