import 'package:flutter/material.dart';

import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';

/// Grid of selectable habit accent colors from [HabitPalette].
class HabitColorPicker extends StatelessWidget {
  const HabitColorPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Currently selected ARGB value.
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const colors = HabitPalette.colors;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (var i = 0; i < colors.length; i++)
          _ColorSwatch(
            color: colors[i],
            selected: colors[i] == selected,
            semanticLabel: 'Color ${i + 1} of ${colors.length}',
            onTap: () => onSelected(colors[i]),
          ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
  });

  final int color;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? HabitPalette.toColor(color) : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: HabitPalette.toColor(color),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, size: 18, color: AppColors.surface)
                : null,
          ),
        ),
      ),
    );
  }
}
