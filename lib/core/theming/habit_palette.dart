import 'package:flutter/material.dart';

/// Accent colors a user can assign to a habit.
///
/// Values are stored in the database as ARGB integers, so entries must never
/// be reordered or changed in place — only appended. The first entry matches
/// the database default for new habits.
abstract final class HabitPalette {
  static const int defaultColor = 0xFF1B7A4E;

  static const List<int> colors = [
    defaultColor, // Emerald
    0xFF0E8A7E, // Teal
    0xFF2F6FDE, // Blue
    0xFF5B5BD6, // Indigo
    0xFF8E4EC6, // Violet
    0xFFC2408F, // Magenta
    0xFFE85D4C, // Coral
    0xFFE07B1F, // Orange
    0xFFD4920A, // Amber
    0xFF6B8E23, // Olive
    0xFF7A5C45, // Cocoa
    0xFF4A5B66, // Slate
  ];

  static const Map<int, String> _colorNames = {
    defaultColor: 'Emerald',
    0xFF0E8A7E: 'Teal',
    0xFF2F6FDE: 'Blue',
    0xFF5B5BD6: 'Indigo',
    0xFF8E4EC6: 'Violet',
    0xFFC2408F: 'Magenta',
    0xFFE85D4C: 'Coral',
    0xFFE07B1F: 'Orange',
    0xFFD4920A: 'Amber',
    0xFF6B8E23: 'Olive',
    0xFF7A5C45: 'Cocoa',
    0xFF4A5B66: 'Slate',
  };

  /// Accessible display name for [argb] (e.g. `'Emerald'`).
  static String nameOf(int argb) => _colorNames[argb] ?? 'Custom color';

  /// Converts a stored ARGB value to a [Color].
  static Color toColor(int argb) => Color(argb);

  /// Soft background tint for icon containers drawn in [argb].
  static Color tint(int argb) => Color(argb).withValues(alpha: 0.14);
}
