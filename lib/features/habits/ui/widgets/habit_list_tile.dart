import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/logic/app_preferences_cubit.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_avatar.dart';
import 'package:habit_tracker/features/habits/ui/widgets/streak_badge.dart';

/// An action offered from a habit row's overflow menu.
class HabitMenuAction {
  const HabitMenuAction({
    required this.label,
    required this.icon,
    required this.onSelected,
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onSelected;
  final bool isDestructive;
}

/// Card row summarizing a habit (icon, name, schedule, optional reminder,
/// streak badge, overflow menu, and navigation chevron).
class HabitListTile extends StatelessWidget {
  const HabitListTile({
    super.key,
    required this.habit,
    required this.actions,
    this.streak = 0,
    this.onTap,
  });

  final Habit habit;
  final List<HabitMenuAction> actions;
  final int streak;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final weekendMask =
        context.watch<AppPreferencesCubit?>()?.state.weekendMask ??
            Schedule.weekends;
    final reminder = habit.reminderMinutes;
    final scheduleLabel = Schedule.label(
      habit.scheduleMask,
      weekendMask: weekendMask,
    );
    final subtitle = reminder != null
        ? '$scheduleLabel · ${ReminderTime.format(reminder)}'
        : scheduleLabel;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
          ),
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
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StreakBadge(streak: streak, showZero: true),
              PopupMenuButton<HabitMenuAction>(
                tooltip: 'Actions for ${habit.name}',
                onSelected: (action) => action.onSelected(),
                itemBuilder: (context) => [
                  for (final action in actions)
                    PopupMenuItem(
                      value: action,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          action.icon,
                          color:
                              action.isDestructive ? colorScheme.error : null,
                        ),
                        title: Text(
                          action.label,
                          style: action.isDestructive
                              ? TextStyle(color: colorScheme.error)
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
        ),
      ),
    );
  }
}
