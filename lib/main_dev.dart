import 'bootstrap.dart';
import 'config/app_config.dart';

/// Точка входу для конфігурації `dev` (development).
///
/// Запуск: `flutter run --flavor dev -t lib/main_dev.dart`
Future<void> main() async {
  await bootstrap(AppConfig.dev);
}
