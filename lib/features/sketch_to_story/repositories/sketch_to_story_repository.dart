import 'dart:io';

import '../models/cerita_model.dart';

/// Kontrak repository untuk menghasilkan cerita interaktif dari gambar anak.
abstract class SketchToStoryRepository {
  Future<CeritaModel> generateStory(File imageFile);
}
