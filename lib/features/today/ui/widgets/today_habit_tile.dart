import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/logic/app_preferences_cubit.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_avatar.dart';
import 'package:habit_tracker/features/habits/ui/widgets/streak_badge.dart';
import 'package:habit_tracker/features/today/logic/cubit/today_cubit.dart';

/// One-tap check-in row for a habit scheduled today, featuring a compact
/// 7-day activity strip underneath the title.
///
/// Tapping anywhere on the card toggles today's completion; long-pressing
/// opens the habit's detail and streak history view.
class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onOpenDetails,
    this.selectedDate,
    this.onToggleDate,
    this.isViewingToday = true,
  });

  final TodayHabit item;
  final VoidCallback onToggle;
  final VoidCallback onOpenDetails;
  final DateTime? selectedDate;
  final ValueChanged<DateTime>? onToggleDate;
  final bool isViewingToday;

  @override
  Widget build(BuildContext context) {
    final habit = item.habit;
    final completed = item.isCompleted;
    final accent = HabitPalette.toColor(habit.color);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final prefs = context.watch<AppPreferencesCubit?>()?.state;
    final firstDayOfWeek = prefs?.firstDayOfWeek ?? WeekdayOrder.defaultFirstDay;
    final weekendMask = prefs?.weekendMask ?? Schedule.weekends;
    final scheduleLabel = Schedule.label(
      habit.scheduleMask,
      weekendMask: weekendMask,
    );

    final completedText = isViewingToday ? 'Completed today' : 'Completed';
    final statusAnnouncement = completed
        ? completedText
        : 'Not completed, $scheduleLabel';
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                              decoration: completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            completed ? completedText : scheduleLabel,
                            style: textTheme.bodyMedium?.copyWith(
                              color: completed
                                  ? accent
                                  : colorScheme.onSurfaceVariant,
                              fontWeight: completed
                                  ? FontWeight.w600
                                  : FontWeight.w400,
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
                if (item.recentDays.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  _MiniDayStrip(
                    days: item.recentDays,
                    accent: accent,
                    firstDayOfWeek: firstDayOfWeek,
                    selectedDate: selectedDate,
                    onToggleDate: onToggleDate,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniDayStrip extends StatelessWidget {
  const _MiniDayStrip({
    required this.days,
    required this.accent,
    required this.firstDayOfWeek,
    this.selectedDate,
    this.onToggleDate,
  });

  final List<HabitHeatmapCell> days;
  final Color accent;
  final int firstDayOfWeek;
  final DateTime? selectedDate;
  final ValueChanged<DateTime>? onToggleDate;

  static const double _cellSize = 14;
  static const double _cellGap = 3.5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final emptyBg = theme.scaffoldBackgroundColor;

    // Organize the 30 days into real calendar week columns starting on the
    // user's configured first day of the week.
    final firstDate = days.first.date;
    final leadingBlanks =
        WeekdayOrder.offsetFromStart(firstDate.weekday, firstDayOfWeek);
    final slots = <HabitHeatmapCell?>[
      for (var i = 0; i < leadingBlanks; i++) null,
      ...days,
    ];
    final weekCount = (slots.length / 7).ceil();
    final completedCount =
        days.where((c) => c.state == HeatmapCellState.completed).length;

    final orderedWeekdays = WeekdayOrder.ordered(firstDayOfWeek);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: emptyBg,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Weekday letters column
          Column(
            children: [
              for (var row = 0; row < 7; row++) ...[
                if (row > 0) const SizedBox(height: _cellGap),
                SizedBox(
                  height: _cellSize,
                  width: 24,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      WeekdayOrder.shortName(orderedWeekdays[row]),
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(width: 6),
          // Crisp square calendar columns (matching HabitHeatmapCard)
          for (var col = 0; col < weekCount; col++) ...[
            if (col > 0) const SizedBox(width: _cellGap),
            Column(
              children: [
                for (var row = 0; row < 7; row++) ...[
                  if (row > 0) const SizedBox(height: _cellGap),
                  _buildCell(
                    col * 7 + row < slots.length ? slots[col * 7 + row] : null,
                    surfaceColor: colorScheme.surface,
                    colorScheme: colorScheme,
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(width: AppSpacing.md),
          // Right-hand 30-day summary
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$completedCount / ${days.length}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Last 30 days',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: LinearProgressIndicator(
                    value: days.isEmpty ? 0 : completedCount / days.length,
                    minHeight: 5,
                    backgroundColor: accent.withValues(alpha: 0.14),
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(
    HabitHeatmapCell? cell, {
    required Color surfaceColor,
    required ColorScheme colorScheme,
  }) {
    if (cell == null) {
      return const SizedBox.square(dimension: _cellSize);
    }

    final (fill, border) = switch (cell.state) {
      HeatmapCellState.completed => (accent, accent),
      HeatmapCellState.missed => (
          accent.withValues(alpha: 0.14),
          accent.withValues(alpha: 0.45),
        ),
      HeatmapCellState.unscheduled || HeatmapCellState.beforeCreation => (
          surfaceColor,
          colorScheme.outline,
        ),
      HeatmapCellState.future => (
          Colors.transparent,
          colorScheme.outline.withValues(alpha: 0.45),
        ),
    };

    final isHighlighted = selectedDate != null
        ? cell.date == selectedDate
        : cell.isToday;

    final box = Container(
      width: _cellSize,
      height: _cellSize,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(
          color: isHighlighted ? colorScheme.onSurface : border,
          width: isHighlighted ? 1.6 : 1,
        ),
      ),
    );

    if (onToggleDate == null || cell.state == HeatmapCellState.future) {
      return box;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick().ignore();
        onToggleDate!(cell.date);
      },
      child: box,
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
