import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';

/// 12-week multi-habit activity heatmap shaded by daily completion intensity.
class AggregateHeatmapCard extends StatelessWidget {
  const AggregateHeatmapCard({
    super.key,
    required this.weeks,
  });

  final List<List<AggregateHeatmapCell>> weeks;

  static const double _dayLabelWidth = 28;
  static const double _cellGap = 4;
  static const List<String> _rowLabels = ['M', '', 'W', '', 'F', '', 'S'];

  static Color _colorForLevel(int level) => switch (level) {
        0 => AppColors.background,
        1 => AppColors.emerald.withValues(alpha: 0.22),
        2 => AppColors.emerald.withValues(alpha: 0.45),
        3 => AppColors.emerald.withValues(alpha: 0.72),
        _ => AppColors.emerald,
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final monthLabels = _computeMonthLabels(weeks);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Activity · Last ${weeks.length} weeks',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'Less',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 4),
              for (var level = 0; level <= 4; level++) ...[
                if (level > 0) const SizedBox(width: 3),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _colorForLevel(level),
                    borderRadius: BorderRadius.circular(2.5),
                    border: Border.all(
                      color: level == 0
                          ? AppColors.border
                          : _colorForLevel(level),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              Text(
                'More',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                ),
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
                              color: AppColors.textMuted,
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
                                    _rowLabels[row],
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.textMuted,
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
                              _AggregateCellBox(
                                cell: weeks[col][row],
                                size: cellSize,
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
    );
  }

  static List<String?> _computeMonthLabels(
    List<List<AggregateHeatmapCell>> weeks,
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

class _AggregateCellBox extends StatelessWidget {
  const _AggregateCellBox({
    required this.cell,
    required this.size,
  });

  final AggregateHeatmapCell cell;
  final double size;

  @override
  Widget build(BuildContext context) {
    final level = cell.intensityLevel;
    final fill = cell.isFuture
        ? Colors.transparent
        : AggregateHeatmapCard._colorForLevel(level);
    final border = cell.isFuture
        ? AppColors.border.withValues(alpha: 0.45)
        : (level == 0 ? AppColors.border : fill);

    final box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: cell.isToday ? AppColors.ink : border,
          width: cell.isToday ? 1.6 : 1,
        ),
      ),
    );

    if (cell.isFuture) return box;

    final dateText = DateFormat('EEE, MMM d').format(cell.date);
    final detail = cell.scheduledCount > 0
        ? '${cell.completedCount} of ${cell.scheduledCount} completed'
        : '${cell.completedCount} completed';

    return Tooltip(
      message: '$dateText · $detail',
      child: box,
    );
  }
}
