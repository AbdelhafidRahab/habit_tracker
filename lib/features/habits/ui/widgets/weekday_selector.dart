import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';

/// Seven circular toggles ordered from [firstDayOfWeek] for editing a weekly
/// schedule.
class WeekdaySelector extends StatelessWidget {
  const WeekdaySelector({
    super.key,
    required this.mask,
    required this.onDayToggled,
    this.activeColor = AppColors.emerald,
    this.firstDayOfWeek = DateTime.monday,
  });

  /// Current schedule bitmask (see [Schedule]).
  final int mask;

  /// Called with the tapped weekday (1 = Monday … 7 = Sunday).
  final ValueChanged<int> onDayToggled;

  final Color activeColor;

  /// First weekday column (`1` = Monday … `7` = Sunday).
  final int firstDayOfWeek;

  @override
  Widget build(BuildContext context) {
    final orderedWeekdays = WeekdayOrder.ordered(firstDayOfWeek);

    return LayoutBuilder(
      builder: (context, constraints) {
        final hitWidth = math.min(48.0, constraints.maxWidth / 7);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final weekday in orderedWeekdays)
              _DayToggle(
                initial: WeekdayOrder.initial(weekday),
                name: WeekdayOrder.fullName(weekday),
                selected: Schedule.isScheduledOn(mask, weekday),
                activeColor: activeColor,
                hitWidth: hitWidth,
                onTap: () => onDayToggled(weekday),
              ),
          ],
        );
      },
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.initial,
    required this.name,
    required this.selected,
    required this.activeColor,
    required this.hitWidth,
    required this.onTap,
  });

  final String initial;
  final String name;
  final bool selected;
  final Color activeColor;
  final double hitWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final circleSize = math.min(40.0, hitWidth - 2);

    return Semantics(
      label: name,
      toggled: selected,
      button: true,
      excludeSemantics: true,
      child: Tooltip(
        message: name,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: SizedBox(
            width: hitWidth,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 160),
                width: circleSize,
                height: circleSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? activeColor : Colors.transparent,
                  border: Border.all(
                    color: selected ? activeColor : colorScheme.outlineVariant,
                  ),
                ),
                child: Text(
                  initial,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color:
                        selected ? Colors.white : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
