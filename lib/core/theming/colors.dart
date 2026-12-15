import 'package:flutter/material.dart';

/// Habit Tracker design tokens — Emerald & Ink (growth, calm, focus) with
/// light and dark surface palettes.
abstract final class AppColors {
  // Brand
  static const Color emerald = Color(0xFF1B7A4E);
  static const Color emeraldDark = Color(0xFF125C3A);
  static const Color emeraldTint = Color(0xFFE6F5EE);
  static const Color ink = Color(0xFF14241C);

  // Status / accents
  static const Color coral = Color(0xFFE85D4C);
  static const Color coralTint = Color(0xFFFDECEA);
  static const Color amber = Color(0xFFD4920A);
  static const Color amberTint = Color(0xFFFDF4DC);
  static const Color success = Color(0xFF1A8050);
  static const Color successTint = Color(0xFFE5F5ED);
  static const Color error = Color(0xFFC0392B);

  // Light surfaces
  static const Color background = Color(0xFFF0F5F2);
  static const Color surface = Color(0xFFFFFFFF);

  // Light text
  static const Color textPrimary = Color(0xFF14241C);
  static const Color textSecondary = Color(0xFF4A6356);
  static const Color textMuted = Color(0xFF8AA396);

  // Light borders
  static const Color border = Color(0xFFD5E5DC);
  static const Color borderStrong = Color(0xFFB0C9BA);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0D1612);
  static const Color darkSurface = Color(0xFF15231C);

  // Dark text
  static const Color darkTextPrimary = Color(0xFFEAF3EE);
  static const Color darkTextSecondary = Color(0xFFA2B9AD);
  static const Color darkTextMuted = Color(0xFF6B8578);

  // Dark borders
  static const Color darkBorder = Color(0xFF23382E);
  static const Color darkBorderStrong = Color(0xFF355244);
}
