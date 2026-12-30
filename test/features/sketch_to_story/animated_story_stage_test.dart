import 'dart:io';

import 'package:sketchoo/features/sketch_to_story/controllers/cerita_controller.dart';
import 'package:sketchoo/features/sketch_to_story/models/cerita_model.dart';
import 'package:sketchoo/features/sketch_to_story/widgets/animated_story_stage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CeritaModel', () {
    test('fromJson parses scenes and falls back safely on unknown enums', () {
      final model = CeritaModel.fromJson({
        'judul': 'Petualangan Roket',
        'pesan_moral': 'Jangan takut bermimpi tinggi.',
        'cutout_image_url': 'https://example.com/roket.png',
        'scenes': [
          {
            'teks': 'Roket meluncur ke angkasa.',
            'scene_theme': 'space',
            'motion_type': 'fly_float',
            'sfx_type': 'sparkle',
            'audio_url': 'https://example.com/audio1.mp3',
          },
          {
            'teks': 'Roket bertemu bintang baru.',
            'scene_theme': 'unknown_theme',
            'motion_type': 'unknown_motion',
            'sfx_type': 'unknown_sfx',
          },
        ],
      });

      expect(model.judul, 'Petualangan Roket');
      expect(model.cutoutImageUrl, 'https://example.com/roket.png');
      expect(model.scenes, hasLength(2));
      expect(model.paragraf, hasLength(2));

      expect(model.scenes[0].sceneTheme, StorySceneTheme.space);
      expect(model.scenes[0].motionType, StoryMotionType.flyFloat);
      expect(model.scenes[0].sfxType, StorySfxType.sparkle);
      expect(model.scenes[0].audioUrl, 'https://example.com/audio1.mp3');

      expect(model.scenes[1].sceneTheme, StorySceneTheme.defaultStage);
      expect(model.scenes[1].motionType, StoryMotionType.idleBounce);
      expect(model.scenes[1].sfxType, StorySfxType.none);
    });
  });

  group('CeritaController', () {
    test('selectScene updates activeSceneIndex and clamps bounds', () {
      final controller = CeritaController(cerita: CeritaModel.mock());

      expect(controller.activeSceneIndex, 0);
      expect(controller.activeScene.sceneTheme, StorySceneTheme.village);

      controller.selectScene(1);
      expect(controller.activeSceneIndex, 1);
      expect(controller.activeScene.sceneTheme, StorySceneTheme.forest);

      controller.selectScene(99);
      expect(controller.activeSceneIndex, 1);

      controller.dispose();
    });
  });

  group('AnimatedStoryStage', () {
    testWidgets('renders stage badge and triggers onCharacterTap', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedStoryStage(
              imageFile: File(''),
              sceneTheme: StorySceneTheme.village,
              motionType: StoryMotionType.driveSlide,
              sceneIndex: 0,
              totalScenes: 2,
              onCharacterTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Adegan 1/2'), findsOneWidget);
      expect(find.text('Ketuk gambar ✨'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.auto_awesome_rounded));
      await tester.pump(const Duration(milliseconds: 200));

      expect(tapped, isTrue);
      expect(find.text('Ketuk gambar ✨'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
