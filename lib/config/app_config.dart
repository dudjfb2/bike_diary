/// Підтримувані середовища виконання застосунку.
enum AppEnvironment {
  dev,
  prod,
}

/// Конфігурація середовища виконання застосунку «Щоденник велосипедиста».
///
/// Дозволяє перемикати параметри між `dev` та `prod` без ручного редагування
/// основного програмного коду — через окремі точки входу (`lib/main_dev.dart`,
/// `lib/main_prod.dart`) або параметр `--dart-define=APP_ENV=dev|prod`.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appTitle,
    required this.environmentLabel,
    required this.enableLogging,
    required this.showEnvBanner,
  });

  final AppEnvironment environment;
  final String appTitle;
  final String environmentLabel;
  final bool enableLogging;
  final bool showEnvBanner;

  bool get isDev => environment == AppEnvironment.dev;
  bool get isProd => environment == AppEnvironment.prod;

  /// Конфігурація для середовища розробки (`dev`).
  static const AppConfig dev = AppConfig(
    environment: AppEnvironment.dev,
    appTitle: 'Bike Diary Dev',
    environmentLabel: 'DEV',
    enableLogging: true,
    showEnvBanner: true,
  );

  /// Конфігурація для промислового середовища (`prod`).
  static const AppConfig prod = AppConfig(
    environment: AppEnvironment.prod,
    appTitle: 'Щоденник велосипедиста (показ для здачі лаби)',
    environmentLabel: 'PROD',
    enableLogging: false,
    showEnvBanner: false,
  );

  /// Поточна активна конфігурація застосунку.
  static AppConfig current = prod;

  /// Повертає конфігурацію за значенням рядкового параметра `APP_ENV`.
  static AppConfig fromEnvironmentName(String envName) {
    switch (envName.trim().toLowerCase()) {
      case 'dev':
      case 'development':
        return dev;
      case 'prod':
      case 'production':
      default:
        return prod;
    }
  }
}
