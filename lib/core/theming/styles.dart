import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

/// Spacing scale — use instead of magic numbers.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radii.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

/// Central [ThemeData] — Plus Jakarta Sans with harmonized light and dark
/// palettes derived dynamically from the chosen brand accent color.
abstract final class AppTheme {
  static const int defaultAccent = 0xFF7C3AED;

  /// Curated app-wide theme accent options.
  static const List<int> accentChoices = [
    defaultAccent, // Royal Violet
    0xFF4F46E5, // Electric Indigo
    0xFF2563EB, // Cobalt Blue
    0xFF0284C7, // Sky Blue
    0xFF0E8A7E, // Teal
    0xFF1B7A4E, // Emerald
    0xFF15803D, // Forest
    0xFFE11D48, // Rose
    0xFFE85D4C, // Sunset Coral
    0xFFEA580C, // Tangerine
    0xFFD97706, // Amber
    0xFF475569, // Slate
  ];

  static ThemeData light({int accentArgb = defaultAccent}) {
    final accent = Color(accentArgb);
    final hue = HSLColor.fromColor(accent).hue;

    // Derive crisp, accent-harmonized light surfaces & ink tokens.
    final scaffoldBackground =
        HSLColor.fromAHSL(1, hue, 0.24, 0.965).toColor();
    final surface = Colors.white;
    final onSurface = HSLColor.fromAHSL(1, hue, 0.28, 0.11).toColor();
    final onSurfaceVariant = HSLColor.fromAHSL(1, hue, 0.16, 0.36).toColor();
    final mutedText = HSLColor.fromAHSL(1, hue, 0.14, 0.56).toColor();
    final outline = HSLColor.fromAHSL(1, hue, 0.22, 0.89).toColor();
    final outlineVariant = HSLColor.fromAHSL(1, hue, 0.22, 0.80).toColor();
    final primary = HSLColor.fromColor(accent)
        .withLightness(HSLColor.fromColor(accent).lightness.clamp(0.38, 0.54))
        .toColor();
    final primaryContainer = HSLColor.fromAHSL(1, hue, 0.65, 0.93).toColor();
    final onPrimaryContainer = HSLColor.fromAHSL(1, hue, 0.55, 0.22).toColor();

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: AppColors.coral,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.coralTint,
      onSecondaryContainer: onSurface,
      tertiary: AppColors.amber,
      onTertiary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      outlineVariant: outlineVariant,
      surfaceTint: Colors.transparent,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: scaffoldBackground,
      mutedText: mutedText,
      snackBackground: surface,
      snackForeground: onSurface,
    );
  }

  static ThemeData dark({int accentArgb = defaultAccent}) {
    final accent = Color(accentArgb);
    final hsl = HSLColor.fromColor(accent);
    final hue = hsl.hue;

    // Derive rich, deep accent-harmonized dark surfaces with strong contrast.
    final scaffoldBackground =
        HSLColor.fromAHSL(1, hue, 0.22, 0.07).toColor();
    final surface = HSLColor.fromAHSL(1, hue, 0.20, 0.115).toColor();
    final onSurface = HSLColor.fromAHSL(1, hue, 0.22, 0.94).toColor();
    final onSurfaceVariant = HSLColor.fromAHSL(1, hue, 0.16, 0.71).toColor();
    final mutedText = HSLColor.fromAHSL(1, hue, 0.13, 0.52).toColor();
    final outline = HSLColor.fromAHSL(1, hue, 0.20, 0.20).toColor();
    final outlineVariant = HSLColor.fromAHSL(1, hue, 0.22, 0.29).toColor();
    final primary = hsl
        .withSaturation((hsl.saturation + 0.05).clamp(0.55, 0.90))
        .withLightness((hsl.lightness + 0.16).clamp(0.58, 0.74))
        .toColor();
    final primaryContainer = HSLColor.fromAHSL(1, hue, 0.42, 0.21).toColor();
    final onPrimaryContainer = HSLColor.fromAHSL(1, hue, 0.65, 0.88).toColor();

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: scaffoldBackground,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: AppColors.coral,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.coral.withValues(alpha: 0.22),
      onSecondaryContainer: onSurface,
      tertiary: AppColors.amber,
      onTertiary: scaffoldBackground,
      error: const Color(0xFFEF7A70),
      onError: scaffoldBackground,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      outlineVariant: outlineVariant,
      surfaceTint: Colors.transparent,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: scaffoldBackground,
      mutedText: mutedText,
      snackBackground: Color.lerp(surface, primary, 0.14)!,
      snackForeground: onSurface,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color mutedText,
    required Color snackBackground,
    required Color snackForeground,
  }) {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme();

    final base = ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme.apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        shape: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.6),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: mutedText),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: colorScheme.onPrimary,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: const CircleBorder(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? colorScheme.primary : mutedText,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colorScheme.primary : mutedText,
            size: 24,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        backgroundColor: snackBackground,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: snackForeground,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: colorScheme.primary,
        insetPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.35),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.lg),
          ),
        ),
      ),
    );
  }
}
