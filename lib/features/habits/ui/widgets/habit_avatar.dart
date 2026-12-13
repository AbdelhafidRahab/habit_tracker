import 'package:flutter/material.dart';

import 'package:habit_tracker/core/icons/habit_icons.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/core/theming/styles.dart';

/// Rounded square showing a habit's icon on a tint of its color.
class HabitAvatar extends StatelessWidget {
  const HabitAvatar({
    super.key,
    required this.iconName,
    required this.color,
    this.size = 44,
  });

  final String iconName;

  /// ARGB color value as stored on the habit.
  final int color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: HabitPalette.tint(color),
        borderRadius: BorderRadius.circular(
          size >= 64 ? AppRadii.lg : AppRadii.md,
        ),
      ),
      child: Icon(
        HabitIcons.resolve(iconName),
        size: size * 0.54,
        color: HabitPalette.toColor(color),
      ),
    );
  }
}
