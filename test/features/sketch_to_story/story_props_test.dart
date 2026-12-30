import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketchoo/features/sketch_to_story/models/cerita_model.dart';
import 'package:sketchoo/features/sketch_to_story/services/story_props.dart';
import 'package:sketchoo/features/sketch_to_story/widgets/animated_story_stage.dart';

void main() {
  List<String> emojis(String text, [String main = '']) => [
    for (final prop in storyPropsIn(text, mainCharacter: main)) prop.emoji,
  ];

  test('mengenali benda dari cerita tanpa menggandakan tokoh utama', () {
    expect(
      emojis(
        'Wah, Kiko menemukan satu wortel yang besar sekali! Dia mengajak Miko '
            'si kelinci kecil untuk makan wortel bersama-sama.',
        'kelinci',
      ),
      ['🥕'],
    );
    expect(emojis('Kiko membagikan ikan asin kesayangannya', 'kucing'), ['🐟']);
  });

  test('urut sesuai cerita, akhiran dan kata ulang dikenali, maksimal tiga', () {
    expect(emojis('Topinya jatuh di bawah pohon-pohon dekat Rumahku'), [
      '🎩',
      '🌳',
      '🏠',
    ]);
    expect(emojis('apel, pisang, jeruk, dan anggur'), ['🍎', '🍌', '🍊']);
  });

  test('tidak salah mengenali kata yang mirip', () {
    expect(emojis('Dia baik hati, belajar tasbih, dan kuenyal'), isEmpty);
    expect(emojis('bunga matahari'), ['🌻']);
    expect(emojis('burung hantu'), ['🦉']);
    expect(emojis('kupu-kupu dan kura-kura'), ['🦋', '🐢']);
    expect(emojis('Kemarin beruang memberi salam'), ['🐻']);
  });

  testWidgets('benda muncul di panggung, bisa diketuk, dan berganti adegan', (
    tester,
  ) async {
    var taps = 0;
    Widget stage(int scene, String text) => MaterialApp(
      home: Scaffold(
        body: AnimatedStoryStage(
          imageFile: File(''),
          sceneTheme: StorySceneTheme.village,
          motionType: StoryMotionType.idleBounce,
          sceneIndex: scene,
          totalScenes: 2,
          props: storyPropsIn(text),
          onPropTap: () => taps++,
        ),
      ),
    );
    await tester.pumpWidget(stage(0, 'menemukan wortel dan pelangi'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('🌈'), findsOneWidget);
    await tester.tap(find.byKey(const Key('story_prop_🥕')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(taps, 1);

    await tester.pumpWidget(stage(1, 'membuka hadiah'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('🥕'), findsNothing);
    expect(find.text('🎁'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
