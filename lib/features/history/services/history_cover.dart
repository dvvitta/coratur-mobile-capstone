import '../../../core/constants/asset_paths.dart';
import '../../jelajah/models/jelajah_stage_models.dart';
import '../../jelajah/services/jelajah_progress_service.dart';

/// Cover bawaan untuk karya yang gambarnya tidak ada di server: permainan
/// Jelajah Cilik dan karya lama.
String historyCoverAsset({required String? type, required String title}) =>
    switch (type) {
      'sketch' || 'sketch_challenge' => _sketchGuide(title),
      'story' => AssetPaths.creativeElephant,
      _ => _jelajahCover(title),
    };

String _sketchGuide(String title) =>
    switch (title.toLowerCase().replaceAll(RegExp('[ -]'), '_')) {
      'bebek' => AssetPaths.sketchGuideBebek,
      'kucing' => AssetPaths.sketchGuideKucing,
      'ikan' => AssetPaths.sketchGuideIkan,
      'kupu_kupu' => AssetPaths.sketchGuideKupuKupu,
      'kura_kura' => AssetPaths.sketchGuideKuraKura,
      _ => AssetPaths.sketchChallenge,
    };

String _jelajahCover(String title) {
  final key = JelajahProgressService.matchStageKeyFromTitle(title);
  if (key == null) return AssetPaths.jelajahCilik;
  for (final (feature, stages) in [
    (JelajahFeatureKind.hitungHewan, hitungHewanStages),
    (JelajahFeatureKind.susunGambar, susunGambarStages),
  ]) {
    for (final stage in stages) {
      if (JelajahProgressService.stageKey(feature, stage.stageId) == key) {
        return stage.previewImage ?? AssetPaths.jelajahCilik;
      }
    }
  }
  return AssetPaths.jelajahKenaliHuruf;
}
