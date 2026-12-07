import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bike_diary/config/app_config.dart';
import 'package:bike_diary/main.dart';

void main() {
  group('AppConfig tests', () {
    test('dev and prod configurations have distinct parameters', () {
      expect(AppConfig.dev.environment, AppEnvironment.dev);
      expect(AppConfig.prod.environment, AppEnvironment.prod);

      expect(AppConfig.dev.isDev, isTrue);
      expect(AppConfig.dev.isProd, isFalse);
      expect(AppConfig.prod.isProd, isTrue);
      expect(AppConfig.prod.isDev, isFalse);

      expect(AppConfig.dev.appTitle, isNot(equals(AppConfig.prod.appTitle)));
      expect(AppConfig.dev.enableLogging, isTrue);
      expect(AppConfig.prod.enableLogging, isFalse);
      expect(AppConfig.dev.showEnvBanner, isTrue);
      expect(AppConfig.prod.showEnvBanner, isFalse);
    });

    test('fromEnvironmentName resolves dev and prod correctly', () {
      expect(AppConfig.fromEnvironmentName('dev'), AppConfig.dev);
      expect(AppConfig.fromEnvironmentName('development'), AppConfig.dev);
      expect(AppConfig.fromEnvironmentName('DEV'), AppConfig.dev);

      expect(AppConfig.fromEnvironmentName('prod'), AppConfig.prod);
      expect(AppConfig.fromEnvironmentName('production'), AppConfig.prod);
      expect(AppConfig.fromEnvironmentName('unknown'), AppConfig.prod);
    });
  });

  group('BikeDiaryApp flavor rendering tests', () {
    testWidgets('shows DEV banner when launched with AppConfig.dev', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const BikeDiaryApp(
          config: AppConfig.dev,
          home: Scaffold(body: Text('Test Home')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Banner), findsOneWidget);
      final banner = tester.widget<Banner>(find.byType(Banner));
      expect(banner.message, 'DEV');
    });

    testWidgets('hides DEV banner when launched with AppConfig.prod', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const BikeDiaryApp(
          config: AppConfig.prod,
          home: Scaffold(body: Text('Test Home')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Banner), findsNothing);
    });
  });
}
