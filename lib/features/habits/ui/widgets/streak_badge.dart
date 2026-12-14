import 'package:flutter/material.dart';

import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/core/theming/styles.dart';

/// Compact coral pill highlighting an active habit streak.
class StreakBadge extends StatelessWidget {
  const StreakBadge({
    super.key,
    required this.streak,
    this.showZero = false,
  });

  final int streak;
  final bool showZero;

  @override
  Widget build(BuildContext context) {
    if (streak <= 0 && !showZero) {
      return const SizedBox.shrink();
    }

    final active = streak > 0;
    final foreground = active ? AppColors.coral : AppColors.textMuted;
    final background = active ? AppColors.coralTint : AppColors.background;
    final semanticLabel =
        streak == 1 ? '1 completion streak' : '$streak completion streak';

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department_rounded,
              size: 16,
              color: foreground,
            ),
            const SizedBox(width: 3),
            Text(
              '$streak',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
