import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'config/app_config.dart';
import 'data/services/crashlytics_service.dart';
import 'data/services/storage_service.dart';
import 'firebase_options.dart';
import 'main.dart';

/// Спільна ініціалізація застосунку для будь-якої конфігурації (`dev` / `prod`).
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.current = config;

  if (config.enableLogging) {
    debugPrint(
      '[AppConfig] Starting "${config.appTitle}" in ${config.environmentLabel} environment',
    );
  }

  // Ініціалізація локального сховища даних (SharedPreferences)
  try {
    await StorageService.instance.init();
  } catch (e) {
    if (config.enableLogging) {
      debugPrint('StorageService initialization warning: $e');
    }
  }

  // Ініціалізація Firebase та Crashlytics
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    CrashlyticsService.instance.initialize();
  } catch (e, stack) {
    if (config.enableLogging) {
      debugPrint('Firebase initialization warning: $e\n$stack');
    }
  }

  runApp(BikeDiaryApp(config: config));
}
