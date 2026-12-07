import 'package:flutter/material.dart';

/// Material 3 colour schemes (light & dark) built from primary #0B6B5D.
class AppTheme {
  AppTheme._();

  // ── Light palette ─────────────────────────────────────────────────────
  static const Color _lightPrimary = Color(0xFF0B6B5D);
  static const Color _lightPrimaryContainer = Color(0xFFBCEBDD);
  static const Color _lightOnPrimaryContainer = Color(0xFF00201B);
  static const Color _lightSurface = Color(0xFFF6FAF8);
  static const Color _lightSurfaceVariant = Color(0xFFE8EFEC);
  static const Color _lightOnSurface = Color(0xFF191C1B);
  static const Color _lightOnSurfaceVariant = Color(0xFF404944);
  static const Color _lightOutline = Color(0xFF6F7976);
  static const Color _lightError = Color(0xFFBA1A1A);

  // ── Dark palette ──────────────────────────────────────────────────────
  static const Color _darkPrimary = Color(0xFF80D6C3);
  static const Color _darkOnPrimary = Color(0xFF00382F);
  static const Color _darkPrimaryContainer = Color(0xFF005044);
  static const Color _darkOnPrimaryContainer = Color(0xFFBCEBDD);
  static const Color _darkSurface = Color(0xFF111413);
  static const Color _darkSurfaceVariant = Color(0xFF1D2422);
  static const Color _darkOnSurface = Color(0xFFE1E3E1);
  static const Color _darkOnSurfaceVariant = Color(0xFFBFC9C5);
  static const Color _darkOutline = Color(0xFF89938F);
  static const Color _darkError = Color(0xFFFFB4AB);

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: _lightPrimary,
    onPrimary: Colors.white,
    primaryContainer: _lightPrimaryContainer,
    onPrimaryContainer: _lightOnPrimaryContainer,
    secondary: _lightPrimaryContainer,
    onSecondary: _lightOnPrimaryContainer,
    secondaryContainer: _lightSurfaceVariant,
    onSecondaryContainer: _lightOnSurface,
    tertiary: _lightPrimary,
    onTertiary: Colors.white,
    tertiaryContainer: _lightPrimaryContainer,
    onTertiaryContainer: _lightOnPrimaryContainer,
    error: _lightError,
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: _lightSurface,
    onSurface: _lightOnSurface,
    onSurfaceVariant: _lightOnSurfaceVariant,
    outline: _lightOutline,
    outlineVariant: Color(0xFFC0C9C5),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: _lightOnSurface,
    onInverseSurface: _lightSurface,
    inversePrimary: _lightPrimaryContainer,
    surfaceTint: _lightPrimary,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: _darkPrimary,
    onPrimary: _darkOnPrimary,
    primaryContainer: _darkPrimaryContainer,
    onPrimaryContainer: _darkOnPrimaryContainer,
    secondary: _darkPrimaryContainer,
    onSecondary: _darkOnPrimaryContainer,
    secondaryContainer: _darkSurfaceVariant,
    onSecondaryContainer: _darkOnSurface,
    tertiary: _darkPrimary,
    onTertiary: _darkOnPrimary,
    tertiaryContainer: _darkPrimaryContainer,
    onTertiaryContainer: _darkOnPrimaryContainer,
    error: _darkError,
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: _darkSurface,
    onSurface: _darkOnSurface,
    onSurfaceVariant: _darkOnSurfaceVariant,
    outline: _darkOutline,
    outlineVariant: Color(0xFF3F4946),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: _darkOnSurface,
    onInverseSurface: _darkSurface,
    inversePrimary: _lightPrimary,
    surfaceTint: _darkPrimary,
  );

  /// Світла тема застосунку.
  static ThemeData get theme => _buildTheme(_lightColorScheme);

  /// Темна тема застосунку.
  static ThemeData get darkTheme => _buildTheme(_darkColorScheme);

  static ThemeData _buildTheme(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w400,
          color: scheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.secondaryContainer,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w500
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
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
          minimumSize: const Size(0, 48),
        ),
      ),
    );
  }
}
