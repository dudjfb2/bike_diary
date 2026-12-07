import 'bootstrap.dart';
import 'config/app_config.dart';

/// Точка входу для конфігурації `prod` (production).
///
/// Запуск: `flutter run --flavor prod -t lib/main_prod.dart`
Future<void> main() async {
  await bootstrap(AppConfig.prod);
}
