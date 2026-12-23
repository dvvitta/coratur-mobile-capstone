import 'dart:io';

import 'package:sketchoo/app/app_router.dart';
import 'package:sketchoo/core/constants/app_routes.dart';
import 'package:sketchoo/features/sketch_challenge/models/sketch_challenge_models.dart';
import 'package:sketchoo/features/sketch_challenge/widgets/instagram_brush_controls.dart';
import 'package:sketchoo/features/sketch_challenge/widgets/instagram_color_bar.dart';
import 'package:sketchoo/features/sketch_challenge/widgets/sketch_canvas_painter.dart';
import 'package:sketchoo/features/sketch_to_story/screens/canvas_sketch_to_story_screen.dart';
import 'package:sketchoo/features/sketch_to_story/screens/sketch_to_story_screen.dart';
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

  Future<void> drawStroke(WidgetTester tester) async {
    final board = find.byKey(const Key('story_canvas_board'));
    final rect = tester.getRect(board);
    await tester.dragFrom(
      Offset(rect.left + 100, rect.top + 180),
      const Offset(90, 70),
    );
    await tester.pump();
  }

  List<DrawnLine> currentLines(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byKey(const Key('story_canvas_board')),
        matching: find.byType(CustomPaint),
      ),
    );
    return (paint.painter! as SketchCanvasPainter).lines;
  }

  testWidgets('menampilkan header, 4 tombol toolbar, slider kiri, dan CTA', (
    tester,
  ) async {
    setSize(tester, const Size(412, 917));
    await tester.pumpWidget(
      const MaterialApp(home: CanvasSketchToStoryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sketch to Story'), findsOneWidget);
    expect(find.text('Buat Cerita'), findsOneWidget);
    expect(
      find.byKey(const Key('story_canvas_brush_button')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('story_canvas_undo_button')), findsOneWidget);
    expect(
      find.byKey(const Key('story_canvas_eraser_button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('story_canvas_palette_button')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('story_canvas_size_slider')), findsOneWidget);

    // Awalnya tray kuas & warna tertutup agar bersih sesuai desain.
    expect(find.byType(InstagramColorBar), findsNothing);
    expect(find.byType(InstagramBrushPickerTray), findsNothing);
  });

  testWidgets(
    'bisa memilih warna dari palet 3 halaman ala Instagram & spektrum bebas',
    (tester) async {
      setSize(tester, const Size(412, 917));
      await tester.pumpWidget(
        const MaterialApp(home: CanvasSketchToStoryScreen()),
      );
      await tester.pumpAndSettle();

      // Buka palet warna ala Instagram
      await tester.tap(find.byKey(const Key('story_canvas_palette_button')));
      await tester.pumpAndSettle();
      expect(find.byType(InstagramColorBar), findsOneWidget);

      // Pindah ke halaman warna ke-2 via dot indikator lalu pilih warna pink
      await tester.tap(find.byKey(const ValueKey('ig_color_page_dot_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ig_color_1_1')));
      await tester.pump();

      // Uji tombol spektrum warna bebas
      await tester.tap(
        find.byKey(const Key('story_canvas_custom_color_button')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('story_hue_slider')), findsOneWidget);
      expect(find.byKey(const Key('story_brightness_slider')), findsOneWidget);

      // Tutup spektrum dan pilih warna merah coral di halaman 1
      await tester.tap(find.byKey(const ValueKey('ig_color_page_dot_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ig_color_0_6')));
      await tester.pump();

      await drawStroke(tester);
      await tester.pumpAndSettle();

      expect(find.byType(InstagramColorBar), findsNothing);
      final lines = currentLines(tester);
      expect(lines.length, 1);
      expect(lines.single.color, InstagramColorBar.colorPages[0][6]);
    },
  );

  testWidgets(
    'bisa memilih kuas ala Instagram (Panah, Stabilo, Neon, Spidol) & ukuran',
    (tester) async {
      setSize(tester, const Size(412, 917));
      await tester.pumpWidget(
        const MaterialApp(home: CanvasSketchToStoryScreen()),
      );
      await tester.pumpAndSettle();

      // Buka tray kuas ala Instagram dan pilih Panah
      await tester.tap(find.byKey(const Key('story_canvas_brush_button')));
      await tester.pumpAndSettle();
      expect(find.byType(InstagramBrushPickerTray), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('story_brush_Panah')));
      await tester.pump();

      // Geser slider ketebalan ke atas agar kuas lebih tebal
      final slider = find.byKey(const Key('story_canvas_size_slider'));
      final sliderRect = tester.getRect(slider);
      await tester.dragFrom(
        sliderRect.center,
        Offset(0, -sliderRect.height * 0.35),
      );
      await tester.pumpAndSettle();

      await drawStroke(tester);
      await tester.pumpAndSettle();

      expect(find.byType(InstagramBrushPickerTray), findsNothing);
      final lines = currentLines(tester);
      expect(lines.length, 1);
      expect(lines.single.brush, SketchBrush.arrow);
      expect(lines.single.strokeWidth, greaterThan(10.0));
    },
  );

  testWidgets('undo, eraser, dan hapus semua bekerja dengan benar', (
    tester,
  ) async {
    setSize(tester, const Size(412, 917));
    await tester.pumpWidget(
      const MaterialApp(home: CanvasSketchToStoryScreen()),
    );
    await tester.pumpAndSettle();

    await drawStroke(tester);
    expect(currentLines(tester).length, 1);

    await tester.tap(find.byKey(const Key('story_canvas_undo_button')));
    await tester.pump();
    expect(currentLines(tester), isEmpty);

    await drawStroke(tester);
    expect(currentLines(tester).length, 1);

    await tester.tap(find.byKey(const Key('story_canvas_eraser_button')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('story_canvas_clear_all_button')),
      findsOneWidget,
    );

    await drawStroke(tester);
    expect(currentLines(tester), isEmpty);

    await tester.tap(find.byKey(const Key('story_canvas_undo_button')));
    await tester.pump();
    expect(currentLines(tester).length, 1);

    await tester.tap(find.byKey(const Key('story_canvas_clear_all_button')));
    await tester.pump();
    expect(currentLines(tester), isEmpty);

    await tester.tap(find.byKey(const Key('story_canvas_undo_button')));
    await tester.pump();
    expect(currentLines(tester).length, 1);
  });

  testWidgets('tombol Buat Cerita mengekspor gambar dan meneruskan hasilnya', (
    tester,
  ) async {
    setSize(tester, const Size(412, 917));
    File? exportedFile;
    List<DrawnLine>? exportedLines;
    Size? exportedSize;
    final fakeFile = File('test_sketch_output.png');

    await tester.pumpWidget(
      MaterialApp(
        home: CanvasSketchToStoryScreen(
          exporter: ({required lines, required canvasSize}) async {
            exportedLines = lines;
            exportedSize = canvasSize;
            return fakeFile;
          },
          onStoryImageReady: (file) => exportedFile = file,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await drawStroke(tester);
    await tester.tap(find.byKey(const Key('story_canvas_submit_button')));
    await tester.pumpAndSettle();

    expect(exportedLines, isNotNull);
    expect(exportedLines!.length, 1);
    expect(exportedSize, isNotNull);
    expect(exportedSize!.width, greaterThan(0));
    expect(exportedSize!.height, greaterThan(0));
    expect(exportedFile, same(fakeFile));
  });

  testWidgets('aman di HP kecil, tablet landscape, dan HP diputar', (
    tester,
  ) async {
    // iPhone SE dengan tray kuas dan palet terbuka
    setSize(tester, const Size(375, 667));
    await tester.pumpWidget(
      const MaterialApp(home: CanvasSketchToStoryScreen()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('story_canvas_brush_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('story_canvas_palette_button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    setSize(tester, const Size(1024, 768));
    await tester.pumpWidget(
      const MaterialApp(home: CanvasSketchToStoryScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Buat Cerita'), findsOneWidget);
    // Di landscape, pilihan kuas, ketebalan, dan warna berada di panel kanan (di luar kanvas).
    final boardRectTablet = tester.getRect(
      find.byKey(const Key('story_canvas_board')),
    );
    final brushTrayRect = tester.getRect(find.byType(InstagramBrushPickerTray));
    final colorBarRect = tester.getRect(find.byType(InstagramColorBar));
    final sizeBarRect = tester.getRect(
      find.byKey(const Key('story_canvas_horizontal_size_slider')),
    );
    expect(brushTrayRect.left, greaterThan(boardRectTablet.right));
    expect(colorBarRect.left, greaterThan(boardRectTablet.right));
    expect(sizeBarRect.left, greaterThan(boardRectTablet.right));
    expect(tester.takeException(), isNull);

    // HP landscape 844x390 juga aman tanpa overflow dan kontrol berada di kanan.
    setSize(tester, const Size(844, 390));
    await tester.pumpWidget(
      const MaterialApp(home: CanvasSketchToStoryScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Buat Cerita'), findsOneWidget);
    expect(find.byType(InstagramBrushPickerTray), findsOneWidget);
    expect(find.byType(InstagramColorBar), findsOneWidget);
    expect(tester.takeException(), isNull);

    setSize(tester, const Size(915, 412));
    await tester.pumpWidget(
      const MaterialApp(home: CanvasSketchToStoryScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Buat Cerita'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opsi Gambar di Canvas pada SketchToStoryScreen membuka kanvas', (
    tester,
  ) async {
    setSize(tester, const Size(412, 917));
    const router = AppRouter();
    await tester.pumpWidget(
      MaterialApp(
        routes: router.routes,
        initialRoute: AppRoutes.sketchToStory,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SketchToStoryScreen), findsOneWidget);
    await tester.tap(find.text('Gambar di\nCanvas'));
    await tester.pump();
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    expect(find.byType(CanvasSketchToStoryScreen), findsOneWidget);
    expect(find.text('Buat Cerita'), findsOneWidget);
  });
}
