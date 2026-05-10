import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Тёмная тема в пастельно-зелёной гамме (mint / sage).
class AppTheme {
  static const _bgDeep = Color(0xFF0A1412);
  static const _surface = Color(0xFF121F1B);
  static const _surfaceHigh = Color(0xFF1B2F29);
  static const _mint = Color(0xFF8FE3C8);
  static const _mintSoft = Color(0xFFB8F0DD);
  static const _sage = Color(0xFF6BA892);
  static const _amberPlan = Color(0xFFE8C98F);

  static ThemeData dark() {
    final scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _mint,
      onPrimary: const Color(0xFF062018),
      primaryContainer: const Color(0xFF1E3D33),
      onPrimaryContainer: _mintSoft,
      secondary: _sage,
      onSecondary: const Color(0xFF0A1614),
      secondaryContainer: const Color(0xFF254038),
      onSecondaryContainer: const Color(0xFFD0EDE2),
      tertiary: _amberPlan,
      onTertiary: const Color(0xFF1F1608),
      tertiaryContainer: const Color(0xFF3D3420),
      onTertiaryContainer: const Color(0xFFFFE7BA),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      surface: _surface,
      onSurface: const Color(0xFFE5F2ED),
      onSurfaceVariant: const Color(0xFFA9C4BA),
      outline: const Color(0xFF4A6B60),
      outlineVariant: const Color(0xFF2D4540),
      shadow: Colors.black,
      scrim: Colors.black54,
      inverseSurface: const Color(0xFFE5F2ED),
      onInverseSurface: const Color(0xFF0A1412),
      inversePrimary: const Color(0xFF1E5C4C),
      surfaceTint: _mint,
      surfaceContainerHighest: _surfaceHigh,
      surfaceContainerHigh: const Color(0xFF172722),
      surfaceContainer: const Color(0xFF142320),
      surfaceContainerLow: const Color(0xFF111E1B),
      surfaceContainerLowest: _bgDeep,
      surfaceBright: const Color(0xFF2A3F38),
      surfaceDim: _bgDeep,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: _bgDeep,
    );

    final textTheme = GoogleFonts.dmSansTextTheme(base.textTheme).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outline.withValues(alpha: 0.45))),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        highlightElevation: 8,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: 0.35)),
    );
  }
}
