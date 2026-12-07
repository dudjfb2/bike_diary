import 'package:flutter/material.dart';
import '../data/services/storage_service.dart';

/// Провайдер стану локальних налаштувань користувача (Provider pattern).
/// Задовольняє вимоги ЛР №5 (п. 4):
/// - Керування користувацькими налаштуваннями
/// - Персистентне збереження на пристрої через [StorageService] (SharedPreferences)
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({StorageService? storageService})
      : _storage = storageService ?? StorageService.instance {
    _loadSettings();
  }

  final StorageService _storage;

  bool _pushNotifications = true;
  String _distanceUnit = 'км';
  String _themeMode = 'system';
  bool _isLoaded = false;

  bool get pushNotifications => _pushNotifications;
  String get distanceUnit => _distanceUnit;
  String get themeMode => _themeMode;
  ThemeMode get flutterThemeMode {
    switch (_themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
  bool get isLoaded => _isLoaded;

  void _loadSettings() {
    _pushNotifications = _storage.getPushNotificationsEnabled();
    _distanceUnit = _storage.getDistanceUnit();
    _themeMode = _storage.getThemeMode();
    _isLoaded = true;
    notifyListeners();
  }

  /// Увімкнення / вимкнення Push-сповіщень зі збереженням на пристрій.
  Future<void> setPushNotifications(bool enabled) async {
    _pushNotifications = enabled;
    notifyListeners();
    await _storage.setPushNotificationsEnabled(enabled);
  }

  /// Зміна одиниць вимірювання (км / милі).
  Future<void> setDistanceUnit(String unit) async {
    _distanceUnit = unit;
    notifyListeners();
    await _storage.setDistanceUnit(unit);
  }

  /// Зміна теми додатку.
  Future<void> setThemeMode(String mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.setThemeMode(mode);
  }
}

