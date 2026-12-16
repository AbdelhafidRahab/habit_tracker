import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_detail_cubit.dart';
import 'package:habit_tracker/features/habits/ui/widgets/completion_rate_cards.dart';
import 'package:habit_tracker/features/habits/ui/widgets/delete_habit_dialog.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_avatar.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_heatmap_card.dart';

/// Displays a single habit's current and longest streaks, 12-week calendar
/// heatmap, and 7 / 30 / 90-day completion rates.
class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HabitDetailCubit, HabitDetailState>(
      builder: (context, state) {
        final loaded = state is HabitDetailLoaded ? state : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(loaded?.habit.name ?? 'Habit'),
            actions: [
              if (loaded != null) ...[
                IconButton(
                  tooltip: 'Edit habit',
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => context.push(
                    AppRoutes.editHabitPath(loaded.habit.id),
                  ),
                ),
                _DetailOverflowMenu(habit: loaded.habit),
              ],
            ],
          ),
          body: switch (state) {
            HabitDetailLoading() =>
              const Center(child: CircularProgressIndicator()),
            HabitDetailNotFound() => const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Habit not found',
                message: 'This habit may have been deleted.',
              ),
            HabitDetailFailure(:final message) => EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Something went wrong',
                message: message,
              ),
            HabitDetailLoaded(:final habit, :final stats) => _HabitDetailBody(
                habit: habit,
                stats: stats,
              ),
          },
        );
      },
    );
  }
}

enum _DetailAction { archive, restore, delete }

class _DetailOverflowMenu extends StatelessWidget {
  const _DetailOverflowMenu({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final isArchived = habit.archivedAt != null;
    final errorColor = Theme.of(context).colorScheme.error;

    return PopupMenuButton<_DetailAction>(
      tooltip: 'More actions',
      onSelected: (action) async {
        final cubit = context.read<HabitDetailCubit>();
        final messenger = ScaffoldMessenger.of(context);
        final router = GoRouter.of(context);

        switch (action) {
          case _DetailAction.archive:
            final ok = await cubit.archive();
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Archived “${habit.name}”'
                        : 'Could not archive this habit.',
                  ),
                ),
              );
          case _DetailAction.restore:
            final ok = await cubit.restore();
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Restored “${habit.name}”'
                        : 'Could not restore this habit.',
                  ),
                ),
              );
          case _DetailAction.delete:
            if (!await confirmDeleteHabit(context, habit.name)) return;
            final ok = await cubit.delete();
            if (ok) {
              if (router.canPop()) {
                router.pop();
              } else {
                router.go(AppRoutes.habits);
              }
            }
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Deleted “${habit.name}”'
                        : 'Could not delete this habit.',
                  ),
                ),
              );
        }
      },
      itemBuilder: (context) => [
        if (isArchived)
          const PopupMenuItem(
            value: _DetailAction.restore,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.unarchive_rounded),
              title: Text('Restore'),
            ),
          )
        else
          const PopupMenuItem(
            value: _DetailAction.archive,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.archive_rounded),
              title: Text('Archive'),
            ),
          ),
        PopupMenuItem(
          value: _DetailAction.delete,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.delete_forever_rounded, color: errorColor),
            title: Text('Delete', style: TextStyle(color: errorColor)),
          ),
        ),
      ],
    );
  }
}

class _HabitDetailBody extends StatelessWidget {
  const _HabitDetailBody({
    required this.habit,
    required this.stats,
  });

  final Habit habit;
  final HabitStats stats;

  @override
  Widget build(BuildContext context) {
    final accent = HabitPalette.toColor(habit.color);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isArchived = habit.archivedAt != null;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (isArchived) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.amber.withValues(alpha: 0.18)
                      : AppColors.amberTint,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.archive_rounded, color: AppColors.amber),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Archived habit — hidden from Today while preserving '
                        'its full streak and completion history.',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            _HeaderCard(
              habit: habit,
              stats: stats,
              accent: accent,
              isArchived: isArchived,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: AppColors.coral,
                    iconBackground: isDark
                        ? AppColors.coral.withValues(alpha: 0.18)
                        : AppColors.coralTint,
                    label: 'Current streak',
                    value: '${stats.streaks.current}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.emoji_events_rounded,
                    iconColor: AppColors.amber,
                    iconBackground: isDark
                        ? AppColors.amber.withValues(alpha: 0.18)
                        : AppColors.amberTint,
                    label: 'Longest streak',
                    value: '${stats.streaks.longest}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.task_alt_rounded,
                    iconColor: colorScheme.primary,
                    iconBackground: colorScheme.primaryContainer,
                    label: 'Total done',
                    value: '${stats.totalCompletions}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            HabitHeatmapCard(
              weeks: stats.heatmapWeeks,
              accentColor: accent,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Completion rate',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            CompletionRateCards(
              last7Days: stats.last7Days,
              last30Days: stats.last30Days,
              last90Days: stats.last90Days,
              accentColor: accent,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.habit,
    required this.stats,
    required this.accent,
    required this.isArchived,
  });

  final Habit habit;
  final HabitStats stats;
  final Color accent;
  final bool isArchived;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final showTodayToggle =
        !isArchived && (stats.scheduledToday || stats.completedToday);
    final reminder = habit.reminderMinutes;
    final subtitle = reminder != null
        ? '${Schedule.label(habit.scheduleMask)} · '
            '${ReminderTime.format(reminder)}'
        : Schedule.label(habit.scheduleMask);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Row(
        children: [
          HabitAvatar(
            iconName: habit.icon,
            color: habit.color,
            size: 56,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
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
          if (showTodayToggle) ...[
            const SizedBox(width: AppSpacing.sm),
            stats.completedToday
                ? OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact().ignore();
                      context.read<HabitDetailCubit>().toggleTodayCompletion();
                    },
                    icon: Icon(Icons.check_circle_rounded, color: accent),
                    label: const Text('Done today'),
                  )
                : FilledButton.tonalIcon(
                    onPressed: () {
                      HapticFeedback.lightImpact().ignore();
                      context.read<HabitDetailCubit>().toggleTodayCompletion();
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Check in'),
                  ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
