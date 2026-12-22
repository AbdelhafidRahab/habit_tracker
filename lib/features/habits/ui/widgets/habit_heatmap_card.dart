import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';

/// Calendar heatmap for a single habit displaying all 7 weekday letters, exact
/// first-of-month labels, optional range selector chips, and horizontal
/// scrolling for long history ranges.
class HabitHeatmapCard extends StatefulWidget {
  const HabitHeatmapCard({
    super.key,
    required this.weeks,
    required this.accentColor,
    this.title,
    this.headerBottom,
    this.onDayTap,
  });

  final List<List<HabitHeatmapCell>> weeks;
  final Color accentColor;
  final String? title;
  final Widget? headerBottom;
  final ValueChanged<DateTime>? onDayTap;

  @override
  State<HabitHeatmapCard> createState() => _HabitHeatmapCardState();
}

class _HabitHeatmapCardState extends State<HabitHeatmapCard> {
  static const double _dayLabelWidth = 28;
  static const double _cellGap = 4;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollToLatest();
  }

  @override
  void didUpdateWidget(covariant HabitHeatmapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weeks.length != widget.weeks.length) {
      _scrollToLatest();
    }
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      if (max > 0) {
        _scrollController.jumpTo(max);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weeks = widget.weeks;
    final accentColor = widget.accentColor;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final restFill = theme.scaffoldBackgroundColor;
    final monthLabels = _computeMonthLabels(weeks);
    final firstWeekday =
        weeks.isNotEmpty && weeks.first.isNotEmpty
            ? weeks.first.first.date.weekday
            : DateTime.monday;
    final orderedWeekdays = WeekdayOrder.ordered(firstWeekday);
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
                    widget.title ?? 'Last ${weeks.length} weeks',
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
            if (widget.headerBottom != null) ...[
              const SizedBox(height: AppSpacing.sm),
              widget.headerBottom!,
            ],
            if (widget.onDayTap != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Tap any past day to mark done or undo',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = weeks.isEmpty ? 12 : weeks.length;
                final available =
                    constraints.maxWidth - _dayLabelWidth - AppSpacing.xs;
                final fitAll = cols <= 14;
                final cellSize = fitAll
                    ? math.max(
                        12.0,
                        math.min(28.0, (available - _cellGap * (cols - 1)) / cols),
                      )
                    : 18.0;

                final gridContent = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (var col = 0; col < weeks.length; col++) ...[
                          if (col > 0) const SizedBox(width: _cellGap),
                          SizedBox(
                            width: cellSize,
                            height: 14,
                            child: OverflowBox(
                              alignment: Alignment.centerLeft,
                              minWidth: 0,
                              maxWidth: 44,
                              child: Text(
                                monthLabels[col] ?? '',
                                maxLines: 1,
                                softWrap: false,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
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
                                  onTap: widget.onDayTap,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ],
                );

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: _dayLabelWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 14 + AppSpacing.xs),
                          for (var row = 0; row < 7; row++) ...[
                            if (row > 0) const SizedBox(height: _cellGap),
                            SizedBox(
                              height: cellSize,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  WeekdayOrder.shortName(orderedWeekdays[row]),
                                  maxLines: 1,
                                  softWrap: false,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: fitAll
                          ? gridContent
                          : Scrollbar(
                              controller: _scrollController,
                              thumbVisibility: true,
                              thickness: 4,
                              radius: const Radius.circular(AppRadii.pill),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: SingleChildScrollView(
                                  controller: _scrollController,
                                  scrollDirection: Axis.horizontal,
                                  child: gridContent,
                                ),
                              ),
                            ),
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

  /// Places each short month name **exactly** on the first column containing
  /// the 1st of that month. Also labels column 0 when column 1 does not start
  /// a new month so the leading edge always has context.
  static List<String?> _computeMonthLabels(
    List<List<HabitHeatmapCell>> weeks,
  ) {
    final labels = List<String?>.filled(weeks.length, null);
    if (weeks.isEmpty) return labels;

    final fmt = DateFormat('MMM');
    for (var col = 0; col < weeks.length; col++) {
      for (final cell in weeks[col]) {
        if (cell.date.day == 1) {
          labels[col] = fmt.format(cell.date);
          break;
        }
      }
    }

    if (labels[0] == null && (weeks.length < 2 || labels[1] == null)) {
      labels[0] = fmt.format(weeks[0].first.date);
    }

    return labels;
  }
}

class _HabitHeatmapCellBox extends StatelessWidget {
  const _HabitHeatmapCellBox({
    required this.cell,
    required this.size,
    required this.accentColor,
    this.onTap,
  });

  final HabitHeatmapCell cell;
  final double size;
  final Color accentColor;
  final ValueChanged<DateTime>? onTap;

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

    final interactive = onTap != null
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick().ignore();
              onTap!(cell.date);
            },
            child: box,
          )
        : box;

    return Tooltip(
      message: '$dateText · $statusText',
      child: interactive,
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
