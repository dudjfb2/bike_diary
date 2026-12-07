import 'package:shared_preferences/shared_preferences.dart';

/// Сервіс локального збереження налаштувань користувача на пристрої
/// з використанням бібліотеки [SharedPreferences].
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  static const String _keyPushEnabled = 'settings_push_notifications';
  static const String _keyUnit = 'settings_distance_unit';
  static const String _keyThemeMode = 'settings_theme_mode';
  static const String _keyPrimaryBikeId = 'settings_primary_bike_id';

  SharedPreferences? _prefs;

  /// Ініціалізація SharedPreferences при старті додатку.
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ── Push Notifications ───────────────────────────────────────────────

  bool getPushNotificationsEnabled() {
    return _prefs?.getBool(_keyPushEnabled) ?? true;
  }

  Future<void> setPushNotificationsEnabled(bool enabled) async {
    await _prefs?.setBool(_keyPushEnabled, enabled);
  }

  // ── Distance Unit (км / милі) ────────────────────────────────────────

  String getDistanceUnit() {
    return _prefs?.getString(_keyUnit) ?? 'км';
  }

  Future<void> setDistanceUnit(String unit) async {
    await _prefs?.setString(_keyUnit, unit);
  }

  // ── Theme Mode ───────────────────────────────────────────────────────

  String getThemeMode() {
    return _prefs?.getString(_keyThemeMode) ?? 'system';
  }

  Future<void> setThemeMode(String mode) async {
    await _prefs?.setString(_keyThemeMode, mode);
  }

  // ── Primary Bike ID ──────────────────────────────────────────────────

  String? getPrimaryBikeId() {
    return _prefs?.getString(_keyPrimaryBikeId);
  }

  Future<void> setPrimaryBikeId(String bikeId) async {
    await _prefs?.setString(_keyPrimaryBikeId, bikeId);
  }
}

