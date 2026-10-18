import 'package:flutter/material.dart';

/// Material 3 colour scheme that mirrors the HTML design.
/// Primary: #0B6B5D · Surface: #F6FAF8 · Secondary container: #E8EFEC
class AppTheme {
  AppTheme._();

  static const Color _primary = Color(0xFF0B6B5D);
  static const Color _primaryContainer = Color(0xFFBCEBDD);
  static const Color _onPrimaryContainer = Color(0xFF00201B);
  static const Color _surface = Color(0xFFF6FAF8);
  static const Color _surfaceVariant = Color(0xFFE8EFEC);
  static const Color _onSurface = Color(0xFF191C1B);
  static const Color _onSurfaceVariant = Color(0xFF404944);
  static const Color _outline = Color(0xFF6F7976);
  static const Color _error = Color(0xFFBA1A1A);

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: _primary,
          onPrimary: Colors.white,
          primaryContainer: _primaryContainer,
          onPrimaryContainer: _onPrimaryContainer,
          secondary: _primaryContainer,
          onSecondary: _onPrimaryContainer,
          secondaryContainer: _surfaceVariant,
          onSecondaryContainer: _onSurface,
          tertiary: _primary,
          onTertiary: Colors.white,
          tertiaryContainer: _primaryContainer,
          onTertiaryContainer: _onPrimaryContainer,
          error: _error,
          onError: Colors.white,
          errorContainer: Color(0xFFFFDAD6),
          onErrorContainer: Color(0xFF410002),
          surface: _surface,
          onSurface: _onSurface,
          onSurfaceVariant: _onSurfaceVariant,
          outline: _outline,
          outlineVariant: Color(0xFFC0C9C5),
          shadow: Colors.black,
          scrim: Colors.black,
          inverseSurface: _onSurface,
          onInverseSurface: _surface,
          inversePrimary: _primaryContainer,
          surfaceTint: _primary,
        ),
        scaffoldBackgroundColor: _surface,
        appBarTheme: const AppBarTheme(
          backgroundColor: _surface,
          foregroundColor: _onSurface,
          elevation: 0,
          scrolledUnderElevation: 1,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w400,
            color: _onSurface,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _surfaceVariant,
          indicatorColor: _primaryContainer,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w500
                  : FontWeight.w400,
              color: states.contains(WidgetState.selected)
                  ? _onSurface
                  : _onSurfaceVariant,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      );
}

