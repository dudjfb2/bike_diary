import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Centralized Crashlytics service for error reporting.
///
/// Supports official Firebase Crashlytics on Android, iOS, macOS,
/// and provides safe fallback logging on Web / Windows / Linux.
class CrashlyticsService {
  CrashlyticsService._();
  static final CrashlyticsService instance = CrashlyticsService._();

  /// Whether Crashlytics is natively supported on the current running platform.
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  /// Initializes Crashlytics handlers for framework and async errors.
  void initialize() {
    if (!isSupported) {
      debugPrint(
        '[CrashlyticsService] Platform is not Android/iOS/macOS. Using safe logging fallback.',
      );
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        debugPrint('[Crashlytics Fallback] Flutter error: ${details.exception}');
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        debugPrint('[Crashlytics Fallback] Uncaught error: $error\n$stack');
        return true;
      };
      return;
    }

    // Enable crash reporting even in debug mode so test errors land in Firebase Console
    FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

    // Pass all uncaught Flutter framework errors to Crashlytics
    FlutterError.onError = (details) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    // Pass all uncaught asynchronous errors to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Sets the current user identifier for crash reports.
  Future<void> setUserId(String userId) async {
    if (!isSupported) {
      debugPrint('[Crashlytics Fallback] setUserIdentifier: $userId');
      return;
    }
    await FirebaseCrashlytics.instance.setUserIdentifier(userId);
  }

  /// Logs a handled (fatal or non-fatal) error to Crashlytics.
  Future<void> recordError(
    dynamic error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async {
    if (!isSupported) {
      debugPrint(
        '[Crashlytics Fallback] recordError (fatal: $fatal, reason: $reason): $error',
      );
      return;
    }
    await FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      reason: reason,
      fatal: fatal,
    );
  }

  /// Generates a test crash for verifying Crashlytics integration.
  void generateTestCrash() {
    if (!isSupported) {
      debugPrint('[Crashlytics Fallback] generateTestCrash triggered.');
      throw Exception('Тестовий збій для перевірки Crashlytics (Platform Fallback)');
    }
    FirebaseCrashlytics.instance.crash();
  }

  /// Logs a custom breadcrumb message to Crashlytics.
  Future<void> log(String message) async {
    if (!isSupported) {
      debugPrint('[Crashlytics Fallback Log] $message');
      return;
    }
    await FirebaseCrashlytics.instance.log(message);
  }
}
