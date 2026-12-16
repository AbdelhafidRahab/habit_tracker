import 'package:flutter/material.dart';

import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_avatar.dart';
import 'package:habit_tracker/features/habits/ui/widgets/streak_badge.dart';
import 'package:habit_tracker/features/today/logic/cubit/today_cubit.dart';

/// One-tap check-in row for a habit scheduled today.
///
/// Tapping anywhere on the card toggles today's completion; long-pressing
/// opens the habit's detail and streak history view.
class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onOpenDetails,
  });

  final TodayHabit item;
  final VoidCallback onToggle;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final habit = item.habit;
    final completed = item.isCompleted;
    final accent = HabitPalette.toColor(habit.color);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    final statusAnnouncement = completed
        ? 'Completed today'
        : 'Not completed, ${Schedule.label(habit.scheduleMask)}';
    final streakAnnouncement = item.currentStreak > 0
        ? ', ${item.currentStreak} completion streak'
        : '';

    return Semantics(
      label: habit.name,
      value: '$statusAnnouncement$streakAnnouncement',
      hint: 'Double-tap to toggle completion, long-press for habit details',
      checked: completed,
      button: true,
      excludeSemantics: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(
            color: completed
                ? accent.withValues(alpha: 0.5)
                : colorScheme.outline,
          ),
        ),
        child: InkWell(
          onTap: onToggle,
          onLongPress: onOpenDetails,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                HabitAvatar(iconName: habit.icon, color: habit.color),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: completed
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                          decoration:
                              completed ? TextDecoration.lineThrough : null,
                          decorationColor: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        completed
                            ? 'Completed today'
                            : Schedule.label(habit.scheduleMask),
                        style: textTheme.bodyMedium?.copyWith(
                          color: completed
                              ? accent
                              : colorScheme.onSurfaceVariant,
                          fontWeight:
                              completed ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.currentStreak > 0) ...[
                  const SizedBox(width: AppSpacing.sm),
                  StreakBadge(streak: item.currentStreak),
                ],
                const SizedBox(width: AppSpacing.sm),
                _CheckIndicator(completed: completed, accent: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckIndicator extends StatelessWidget {
  const _CheckIndicator({
    required this.completed,
    required this.accent,
  });

  final bool completed;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final outlineVariant = Theme.of(context).colorScheme.outlineVariant;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed ? accent : Colors.transparent,
        border: Border.all(
          color: completed ? accent : outlineVariant,
          width: 2,
        ),
      ),
      child: completed
          ? const Icon(Icons.check_rounded, size: 20, color: Colors.white)
          : null,
    );
  }
}
