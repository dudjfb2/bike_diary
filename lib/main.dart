import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';
import 'bootstrap.dart';
import 'config/app_config.dart';
import 'data/repositories/auth_repository.dart';
import 'data/services/analytics_service.dart';
import 'providers/auth_provider.dart';
import 'providers/bikes_provider.dart';
import 'providers/media_upload_provider.dart';
import 'providers/rides_provider.dart';
import 'providers/service_provider.dart';
import 'providers/settings_provider.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/home/home_screen.dart';
import 'ui/features/login/login_screen.dart';

Future<void> main() async {
  const envName = String.fromEnvironment('APP_ENV', defaultValue: 'prod');
  await bootstrap(AppConfig.fromEnvironmentName(envName));
}

/// Головний кореневий віджет застосунку «Щоденник велосипедиста».
/// Налаштований на роботу з MultiProvider для інжекції стану (Provider pattern).
class BikeDiaryApp extends StatelessWidget {
  const BikeDiaryApp({super.key, this.home, this.config});

  final Widget? home;
  final AppConfig? config;

  @override
  Widget build(BuildContext context) {
    final activeConfig = config ?? AppConfig.current;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RidesProvider()),
        ChangeNotifierProvider(create: (_) => BikesProvider()),
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => MediaUploadProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: activeConfig.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.flutterThemeMode,
          navigatorObservers: [
            AnalyticsService.instance.observer,
          ],
          builder: (context, child) {
            if (!activeConfig.showEnvBanner || child == null) {
              return child ?? const SizedBox.shrink();
            }
            return Banner(
              message: activeConfig.environmentLabel,
              location: BannerLocation.topEnd,
              color: Colors.deepOrange,
              child: child,
            );
          },
          home: home ?? const AuthGate(),
        ),
      ),
    );
  }
}

/// Шлюз авторизації (AuthGate).
/// Автоматично управляє відновленням сесії, персистентним логіном та
/// перенаправленням на екран входу або головний екран.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthRepository.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
