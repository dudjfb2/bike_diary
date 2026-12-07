import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

/// Centralized analytics service wrapping Firebase Analytics.
///
/// Logs screen views, custom events, and user properties.
/// Includes graceful fallback handling for platforms where Firebase Analytics
/// is not natively supported (Windows / Linux).
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  /// Whether Firebase Analytics is officially supported on this platform.
  bool get isSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  FirebaseAnalytics? get _analytics =>
      isSupported ? FirebaseAnalytics.instance : null;

  /// Firebase Analytics observer for automatic route tracking.
  NavigatorObserver get observer {
    if (isSupported) {
      try {
        return FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance);
      } catch (_) {
        return _FallbackRouteObserver();
      }
    }
    return _FallbackRouteObserver();
  }

  /// Logs a screen view event.
  Future<void> logScreenView(String screenName) async {
    if (!isSupported) {
      debugPrint('[Analytics Fallback] Screen view: $screenName');
      return;
    }
    try {
      await _analytics?.logScreenView(screenName: screenName);
    } catch (e) {
      debugPrint('[Analytics] logScreenView error: $e');
    }
  }

  /// Logs a custom event (e.g. login method, ride added).
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    if (!isSupported) {
      debugPrint('[Analytics Fallback] Event: $name, params: $parameters');
      return;
    }
    try {
      await _analytics?.logEvent(name: name, parameters: parameters);
    } catch (e) {
      debugPrint('[Analytics] logEvent error: $e');
    }
  }

  /// Logs a login event with the method used.
  Future<void> logLogin(String method) async {
    if (!isSupported) {
      debugPrint('[Analytics Fallback] logLogin: $method');
      return;
    }
    try {
      await _analytics?.logLogin(loginMethod: method);
    } catch (e) {
      debugPrint('[Analytics] logLogin error: $e');
    }
  }

  /// Logs a sign-up event.
  Future<void> logSignUp(String method) async {
    if (!isSupported) {
      debugPrint('[Analytics Fallback] logSignUp: $method');
      return;
    }
    try {
      await _analytics?.logSignUp(signUpMethod: method);
    } catch (e) {
      debugPrint('[Analytics] logSignUp error: $e');
    }
  }

  /// Sets the current user ID for analytics.
  Future<void> setUserId(String? userId) async {
    if (!isSupported) {
      debugPrint('[Analytics Fallback] setUserId: $userId');
      return;
    }
    try {
      await _analytics?.setUserId(id: userId);
    } catch (e) {
      debugPrint('[Analytics] setUserId error: $e');
    }
  }
}

class _FallbackRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route.settings.name != null) {
      debugPrint('[Analytics Fallback Route] didPush: ${route.settings.name}');
    }
  }
}
