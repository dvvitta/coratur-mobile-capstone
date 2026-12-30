import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/app_dependencies.dart';
import 'app/sketchoo_app.dart';
import 'core/services/background_music.dart';
import 'core/services/sfx_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Abaikan jika .env tidak ditemukan, fallback ke mock/default
  }

  final envUrl = dotenv.env['API_BASE_URL']?.trim();
  final apiBaseUrl = (envUrl != null && envUrl.isNotEmpty)
      ? envUrl
      : 'https://api.strkom.id/api/v1';
  final dependencies = AppDependencies.production(
    apiBaseUrl: apiBaseUrl,
    googleWebClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID'],
  );
  await dependencies.sessionStore.restore();

  await BackgroundMusic.loadSetting();
  unawaited(SfxService.instance.initialize());

  runApp(SketchooApp(dependencies: dependencies));
}
