import 'package:flutter/material.dart';

/// Habit Tracker design tokens — Royal Violet & Ink (focus, clarity, momentum)
/// with light and dark surface palettes.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryDark = Color(0xFF5B21B6);
  static const Color primaryTint = Color(0xFFF3EEFF);
  static const Color ink = Color(0xFF181426);

  // Status / accents
  static const Color coral = Color(0xFFE85D4C);
  static const Color coralTint = Color(0xFFFDECEA);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberTint = Color(0xFFFEF3C7);
  static const Color success = Color(0xFF1A8050);
  static const Color successTint = Color(0xFFE5F5ED);
  static const Color error = Color(0xFFC0392B);

  // Light surfaces
  static const Color background = Color(0xFFF6F5FA);
  static const Color surface = Color(0xFFFFFFFF);

  // Light text
  static const Color textPrimary = Color(0xFF181426);
  static const Color textSecondary = Color(0xFF564F6B);
  static const Color textMuted = Color(0xFF8C84A3);

  // Light borders
  static const Color border = Color(0xFFE3DFEE);
  static const Color borderStrong = Color(0xFFC8C0DC);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF110E1B);
  static const Color darkSurface = Color(0xFF1A1629);

  // Dark text
  static const Color darkTextPrimary = Color(0xFFF2EFFA);
  static const Color darkTextSecondary = Color(0xFFB3AAC9);
  static const Color darkTextMuted = Color(0xFF7C7294);

  // Dark borders
  static const Color darkBorder = Color(0xFF2B2442);
  static const Color darkBorderStrong = Color(0xFF3E345E);
}
