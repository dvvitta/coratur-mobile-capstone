import 'package:sketchoo/features/sketch_to_story/controllers/cerita_controller.dart';
import 'package:sketchoo/features/sketch_to_story/models/cerita_model.dart';
import 'package:sketchoo/features/sketch_to_story/services/story_sfx_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StorySfxService', () {
    test('builds valid RIFF WAV bytes for every active StorySfxType', () {
      for (final sfx in StorySfxType.values) {
        if (sfx == StorySfxType.none) continue;
        final bytes = StorySfxService.buildWavBytes(sfx);
        expect(bytes.length, greaterThan(44));
        // RIFF .... WAVE
        expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
        expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      }
    });
  });

  group('CeritaController SFX', () {
    test('triggers SFX on character tap and respects mute toggle', () {
      final controller = CeritaController(cerita: CeritaModel.mock());
      final played = <StorySfxType>[];
      controller.onPlaySfx = played.add;

      controller.tappedCharacter();
      expect(played, [StorySfxType.horn]);

      controller.toggleSfxMute();
      expect(controller.isSfxMuted, isTrue);

      controller.tappedCharacter();
      expect(played, [StorySfxType.horn]);

      controller.toggleSfxMute();
      controller.selectScene(1);
      expect(played, [StorySfxType.horn, StorySfxType.sparkle]);

      controller.dispose();
    });
  });
}
