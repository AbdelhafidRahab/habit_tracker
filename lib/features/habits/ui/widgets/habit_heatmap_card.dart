import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';

/// 12-week calendar heatmap for a single habit, ordered from the week's first
/// weekday row.
class HabitHeatmapCard extends StatelessWidget {
  const HabitHeatmapCard({
    super.key,
    required this.weeks,
    required this.accentColor,
  });

  final List<List<HabitHeatmapCell>> weeks;
  final Color accentColor;

  static const double _dayLabelWidth = 28;
  static const double _cellGap = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final restFill = theme.scaffoldBackgroundColor;
    final monthLabels = _computeMonthLabels(weeks);
    final firstWeekday =
        weeks.isNotEmpty && weeks.first.isNotEmpty
            ? weeks.first.first.date.weekday
            : DateTime.monday;
    final rowLabels = _rowLabelsFor(firstWeekday);

    final completedDaysCount = weeks
        .expand((col) => col)
        .where((cell) => cell.state == HeatmapCellState.completed)
        .length;

    return Semantics(
      container: true,
      label: '${weeks.length}-week calendar heatmap: '
          '$completedDaysCount completed days',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Last ${weeks.length} weeks',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _LegendItem(
                color: accentColor,
                borderColor: accentColor,
                label: 'Done',
              ),
              const SizedBox(width: AppSpacing.sm),
              _LegendItem(
                color: accentColor.withValues(alpha: 0.14),
                borderColor: accentColor.withValues(alpha: 0.45),
                label: 'Missed',
              ),
              const SizedBox(width: AppSpacing.sm),
              _LegendItem(
                color: restFill,
                borderColor: colorScheme.outline,
                label: 'Rest',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = weeks.isEmpty ? 12 : weeks.length;
              final available =
                  constraints.maxWidth - _dayLabelWidth - AppSpacing.xs;
              final rawSize = (available - _cellGap * (cols - 1)) / cols;
              final cellSize = math.max(12.0, math.min(28.0, rawSize));

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: _dayLabelWidth + AppSpacing.xs),
                      for (var col = 0; col < weeks.length; col++) ...[
                        if (col > 0) const SizedBox(width: _cellGap),
                        SizedBox(
                          width: cellSize,
                          child: Text(
                            monthLabels[col] ?? '',
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.visible,
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: _dayLabelWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var row = 0; row < 7; row++) ...[
                              if (row > 0) const SizedBox(height: _cellGap),
                              SizedBox(
                                height: cellSize,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    rowLabels[row],
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      for (var col = 0; col < weeks.length; col++) ...[
                        if (col > 0) const SizedBox(width: _cellGap),
                        Column(
                          children: [
                            for (var row = 0; row < 7; row++) ...[
                              if (row > 0) const SizedBox(height: _cellGap),
                              _HabitHeatmapCellBox(
                                cell: weeks[col][row],
                                size: cellSize,
                                accentColor: accentColor,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    ),
    );
  }

  static List<String> _rowLabelsFor(int firstDayOfWeek) {
    final ordered = WeekdayOrder.ordered(firstDayOfWeek);
    return [
      for (var i = 0; i < 7; i++)
        i.isEven ? WeekdayOrder.initial(ordered[i]) : '',
    ];
  }

  static List<String?> _computeMonthLabels(
    List<List<HabitHeatmapCell>> weeks,
  ) {
    final labels = List<String?>.filled(weeks.length, null);
    final fmt = DateFormat('MMM');
    int? lastMonth;
    int lastLabelCol = -3;

    for (var col = 0; col < weeks.length; col++) {
      final firstDay = weeks[col].first.date;
      final lastDay = weeks[col].last.date;
      final anchor = firstDay.month != lastDay.month ? lastDay : firstDay;
      if (lastMonth != anchor.month) {
        lastMonth = anchor.month;
        if (col - lastLabelCol >= 2) {
          labels[col] = fmt.format(anchor);
          lastLabelCol = col;
        }
      }
    }
    return labels;
  }
}

class _HabitHeatmapCellBox extends StatelessWidget {
  const _HabitHeatmapCellBox({
    required this.cell,
    required this.size,
    required this.accentColor,
  });

  final HabitHeatmapCell cell;
  final double size;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (fill, border) = switch (cell.state) {
      HeatmapCellState.completed => (accentColor, accentColor),
      HeatmapCellState.missed => (
          accentColor.withValues(alpha: 0.14),
          accentColor.withValues(alpha: 0.45),
        ),
      HeatmapCellState.unscheduled || HeatmapCellState.beforeCreation => (
          theme.scaffoldBackgroundColor,
          colorScheme.outline,
        ),
      HeatmapCellState.future => (
          Colors.transparent,
          colorScheme.outline.withValues(alpha: 0.45),
        ),
    };

    final box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: cell.isToday ? colorScheme.onSurface : border,
          width: cell.isToday ? 1.6 : 1,
        ),
      ),
    );

    if (cell.state == HeatmapCellState.future) {
      return box;
    }

    final dateText = DateFormat('EEE, MMM d').format(cell.date);
    final statusText = switch (cell.state) {
      HeatmapCellState.completed => 'Completed',
      HeatmapCellState.missed => 'Missed',
      HeatmapCellState.unscheduled => 'Rest day',
      HeatmapCellState.beforeCreation => 'Not tracked yet',
      HeatmapCellState.future => '',
    };

    return Tooltip(
      message: '$dateText · $statusText',
      child: box,
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.borderColor,
    required this.label,
  });

  final Color color;
  final Color borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.5),
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
