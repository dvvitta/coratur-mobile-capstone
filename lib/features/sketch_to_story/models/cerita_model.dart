import 'dart:io';

/// Tema latar panggung cerita yang didukung oleh [AnimatedStoryStage].
enum StorySceneTheme {
  village('village'),
  forest('forest'),
  ocean('ocean'),
  sky('sky'),
  home('home'),
  space('space'),
  defaultStage('default_stage');

  const StorySceneTheme(this.wireValue);

  final String wireValue;

  static StorySceneTheme fromWire(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final theme in StorySceneTheme.values) {
      if (theme.wireValue == normalized || theme.name.toLowerCase() == normalized) {
        return theme;
      }
    }
    return StorySceneTheme.defaultStage;
  }
}

/// Jenis gerak prosedural karakter pada panggung cerita.
enum StoryMotionType {
  idleBounce('idle_bounce'),
  walkHop('walk_hop'),
  driveSlide('drive_slide'),
  flyFloat('fly_float'),
  swimWave('swim_wave'),
  celebrateSpin('celebrate_spin');

  const StoryMotionType(this.wireValue);

  final String wireValue;

  static StoryMotionType fromWire(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final motion in StoryMotionType.values) {
      if (motion.wireValue == normalized ||
          motion.name.toLowerCase() == normalized) {
        return motion;
      }
    }
    return StoryMotionType.idleBounce;
  }
}

/// Efek suara opsional per adegan atau saat karakter diketuk.
enum StorySfxType {
  none('none'),
  sparkle('sparkle'),
  boing('boing'),
  horn('horn'),
  birds('birds'),
  splash('splash');

  const StorySfxType(this.wireValue);

  final String wireValue;

  static StorySfxType fromWire(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final sfx in StorySfxType.values) {
      if (sfx.wireValue == normalized || sfx.name.toLowerCase() == normalized) {
        return sfx;
      }
    }
    return StorySfxType.none;
  }
}

/// Satu adegan cerita yang memasangkan teks paragraf dengan arahan visual & audio.
class StoryScene {
  const StoryScene({
    required this.teks,
    this.sceneTheme = StorySceneTheme.defaultStage,
    this.motionType = StoryMotionType.idleBounce,
    this.sfxType = StorySfxType.none,
    this.audioUrl,
  });

  final String teks;
  final StorySceneTheme sceneTheme;
  final StoryMotionType motionType;
  final StorySfxType sfxType;
  final String? audioUrl;

  factory StoryScene.fromJson(Map<String, dynamic> json) {
    return StoryScene(
      teks: (json['teks'] ?? json['text'] ?? '').toString(),
      sceneTheme: StorySceneTheme.fromWire(
        (json['scene_theme'] ?? json['sceneTheme'])?.toString(),
      ),
      motionType: StoryMotionType.fromWire(
        (json['motion_type'] ?? json['motionType'])?.toString(),
      ),
      sfxType: StorySfxType.fromWire(
        (json['sfx_type'] ?? json['sfxType'])?.toString(),
      ),
      audioUrl: (json['audio_url'] ?? json['audioUrl'])?.toString(),
    );
  }
}

/// Data model untuk satu cerita hasil Sketch to Story.
///
/// Berisi judul, daftar adegan ([scenes]), pesan moral, dan referensi gambar.
class CeritaModel {
  CeritaModel({
    required this.judul,
    List<StoryScene>? scenes,
    List<String>? paragraf,
    required this.pesanMoral,
    required this.imageFile,
    this.cutoutImageUrl,
    this.detectedObject = '',
  }) : assert(
         scenes != null || paragraf != null,
         'Either scenes or paragraf must be provided.',
       ),
       scenes =
           scenes ??
           (paragraf ?? const <String>[])
               .map((p) => StoryScene(teks: p))
               .toList(growable: false);

  final String judul;

  /// Daftar adegan cerita beserta metadata animasi dan audio.
  final List<StoryScene> scenes;

  /// Isi cerita dipecah per-paragraf (kompatibel dengan tampilan teks lama).
  List<String> get paragraf =>
      scenes.map((scene) => scene.teks).toList(growable: false);

  final String pesanMoral;

  /// Gambar yang diunggah/digambar user.
  final File imageFile;

  /// URL gambar karakter transparan hasil cutout dari backend (opsional).
  final String? cutoutImageUrl;

  /// Tokoh utama yang dikenali dari gambar anak, misalnya "kelinci".
  final String detectedObject;

  factory CeritaModel.fromJson(
    Map<String, dynamic> json, {
    File? imageFile,
  }) {
    final rawScenes = json['scenes'];
    final parsedScenes = <StoryScene>[];

    if (rawScenes is List) {
      for (final item in rawScenes) {
        if (item is Map<String, dynamic>) {
          parsedScenes.add(StoryScene.fromJson(item));
        } else if (item is Map) {
          parsedScenes.add(
            StoryScene.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    if (parsedScenes.isEmpty && json['paragraf'] is List) {
      for (final p in json['paragraf'] as List) {
        parsedScenes.add(StoryScene(teks: p.toString()));
      }
    }

    return CeritaModel(
      judul: (json['judul'] ?? 'Cerita dari Gambarmu').toString(),
      scenes: parsedScenes,
      pesanMoral: (json['pesan_moral'] ?? json['pesanMoral'] ?? '').toString(),
      imageFile: imageFile ?? File(''),
      cutoutImageUrl:
          (json['cutout_image_url'] ?? json['cutoutImageUrl'])?.toString(),
      detectedObject: (json['detected_object'] ?? '').toString(),
    );
  }

  /// Placeholder / mock data untuk preview & development.
  static CeritaModel mock({File? imageFile}) => CeritaModel(
    judul: 'Mobil Merah yang Baik Hati',
    scenes: const [
      StoryScene(
        teks:
            'Di sebuah desa kecil, ada sebuah mobil merah yang selalu membantu '
            'teman-temannya. Suatu hari, mobil merah melihat seekor kelinci '
            'kesulitan membawa barang yang berat.',
        sceneTheme: StorySceneTheme.village,
        motionType: StoryMotionType.driveSlide,
        sfxType: StorySfxType.horn,
      ),
      StoryScene(
        teks:
            'Mobil merah pun berhenti dan membantunya membawa. Mereka bekerja '
            'sama hingga barang itu sampai ke tempat tujuan. Sejak saat itu, '
            'semua hewan di desa selalu mengingat kebaikan mobil merah.',
        sceneTheme: StorySceneTheme.forest,
        motionType: StoryMotionType.celebrateSpin,
        sfxType: StorySfxType.sparkle,
      ),
    ],
    pesanMoral: 'Berbuat baik selalu membawa hal yang lebih baik.',
    imageFile: imageFile ?? File(''),
  );
}
