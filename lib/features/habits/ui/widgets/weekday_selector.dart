import 'package:flutter/material.dart';

import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';

/// Seven circular toggles (Monday → Sunday) for editing a weekly schedule.
class WeekdaySelector extends StatelessWidget {
  const WeekdaySelector({
    super.key,
    required this.mask,
    required this.onDayToggled,
    this.activeColor = AppColors.emerald,
  });

  /// Current schedule bitmask (see [Schedule]).
  final int mask;

  /// Called with the tapped weekday (1 = Monday … 7 = Sunday).
  final ValueChanged<int> onDayToggled;

  final Color activeColor;

  static const List<String> _initials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var weekday = DateTime.monday;
            weekday <= DateTime.sunday;
            weekday++)
          _DayToggle(
            initial: _initials[weekday - 1],
            name: _names[weekday - 1],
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
                color: selected ? activeColor : AppColors.borderStrong,
              ),
            ),
            child: Text(
              initial,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.textSecondary,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
