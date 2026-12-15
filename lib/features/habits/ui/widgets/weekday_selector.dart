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

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final weekday in orderedWeekdays)
          _DayToggle(
            initial: WeekdayOrder.initial(weekday),
            name: WeekdayOrder.fullName(weekday),
            selected: Schedule.isScheduledOn(mask, weekday),
            activeColor: activeColor,
            onTap: () => onDayToggled(weekday),
          ),
      ],
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.initial,
    required this.name,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String initial;
  final String name;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Tooltip(
      message: name,
      child: Semantics(
        label: name,
        toggled: selected,
        button: true,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 40,
            height: 40,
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
                color: selected ? Colors.white : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
