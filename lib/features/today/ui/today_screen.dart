import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/core/widgets/modern_app_bar.dart';
import 'package:habit_tracker/features/today/logic/cubit/today_cubit.dart';
import 'package:habit_tracker/features/today/ui/widgets/today_habit_tile.dart';
import 'package:habit_tracker/features/today/ui/widgets/today_progress_card.dart';

/// Daily check-in view displaying habits scheduled for the current weekday.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<TodayCubit>().refreshIfDayChanged();
    }
  }

  Future<void> _toggle(BuildContext context, int habitId) async {
    final cubit = context.read<TodayCubit>();
    final messenger = ScaffoldMessenger.of(context);
    _triggerHaptic();
    final ok = await cubit.toggleCompletion(habitId);
    if (!ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not update completion.')),
        );
    }
  }

  Future<void> _toggleForDate(
    BuildContext context,
    int habitId,
    DateTime date,
  ) async {
    final cubit = context.read<TodayCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await cubit.toggleCompletionForDate(habitId, date);
    if (!ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not update completion.')),
        );
    }
  }

  Future<void> _pickDate(BuildContext context, DateTime selectedDate) async {
    final cubit = context.read<TodayCubit>();
    final today = cubit.todayDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.isAfter(today) ? today : selectedDate,
      firstDate: DateTime(today.year - 10),
      lastDate: today,
    );
    if (picked != null && mounted) {
      cubit.selectDate(picked);
    }
  }

  static String _titleForDate(DateTime date, DateTime today) {
    if (date == today) return 'Today';
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    if (date == yesterday) return 'Yesterday';
    return DateFormat('EEE, MMM d').format(date);
  }

  static void _triggerHaptic() {
    HapticFeedback.lightImpact().ignore();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayCubit, TodayState>(
      builder: (context, state) {
        final cubit = context.read<TodayCubit>();
        final today = cubit.todayDate;
        final isViewingToday = cubit.isViewingToday;

        final title = switch (state) {
          TodayLoaded(:final date) => _titleForDate(date, today),
          _ => 'Today',
        };

        final subtitle = switch (state) {
          TodayLoaded(:final date, :final hasActiveHabits)
              when hasActiveHabits =>
            isViewingToday
                ? DateFormat('EEEE, MMM d').format(date)
                : DateFormat('EEEE, MMM d, y').format(date),
          TodayLoaded() => 'Build lasting habits',
          _ => null,
        };

        final loadedState = state is TodayLoaded ? state : null;

        return Scaffold(
          appBar: ModernAppBar(
            title: title,
            subtitle: subtitle,
            actions: [
              if (loadedState != null && loadedState.hasActiveHabits) ...[
                if (!isViewingToday) ...[
                  AppBarActionChip(
                    icon: Icons.today_rounded,
                    tooltip: 'Jump back to today',
                    onPressed: cubit.goToToday,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                _AppBarDateControls(
                  isToday: isViewingToday,
                  onPreviousDay: cubit.previousDay,
                  onPickDate: () => _pickDate(context, loadedState.date),
                  onNextDay: cubit.nextDay,
                ),
              ],
            ],
          ),
          floatingActionButton: FloatingActionButton(
            heroTag: 'today_fab',
            tooltip: 'New habit',
            onPressed: () => context.push(AppRoutes.newHabit),
            child: const Icon(Icons.add_rounded),
          ),
          body: switch (state) {
            TodayLoading() =>
              const Center(child: CircularProgressIndicator()),
            TodayFailure(:final message) => EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Something went wrong',
                message: message,
              ),
            TodayLoaded(:final hasActiveHabits) when !hasActiveHabits =>
              EmptyState(
                icon: Icons.spa_rounded,
                title: 'No habits yet',
                message: 'Start small — add your first habit and check it off '
                    'each day.',
                action: FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.newHabit),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create habit'),
                ),
              ),
            TodayLoaded(:final date, :final habits) => _TodayHabitList(
                date: date,
                isToday: isViewingToday,
                habits: habits,
                onToggle: (id) => _toggle(context, id),
                onToggleDate: (id, day) => _toggleForDate(context, id, day),
              ),
          },
        );
      },
    );
  }
}

class _AppBarDateControls extends StatelessWidget {
  const _AppBarDateControls({
    required this.isToday,
    required this.onPreviousDay,
    required this.onPickDate,
    required this.onNextDay,
  });

  final bool isToday;
  final VoidCallback onPreviousDay;
  final VoidCallback onPickDate;
  final VoidCallback onNextDay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(color: colorScheme.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DateControlButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous day',
            onPressed: onPreviousDay,
          ),
          Container(
            width: 1,
            height: 20,
            color: colorScheme.outline.withValues(alpha: 0.7),
          ),
          _DateControlButton(
            icon: Icons.calendar_today_rounded,
            iconSize: 16,
            tooltip: 'Pick a date',
            onPressed: onPickDate,
          ),
          Container(
            width: 1,
            height: 20,
            color: colorScheme.outline.withValues(alpha: 0.7),
          ),
          _DateControlButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next day',
            onPressed: isToday ? null : onNextDay,
          ),
        ],
      ),
    );
  }
}

class _DateControlButton extends StatelessWidget {
  const _DateControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconSize = 20,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 38,
          height: 44,
          child: Icon(
            icon,
            size: iconSize,
            color: enabled
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}

class _TodayHabitList extends StatelessWidget {
  const _TodayHabitList({
    required this.date,
    required this.isToday,
    required this.habits,
    required this.onToggle,
    required this.onToggleDate,
  });

  final DateTime date;
  final bool isToday;
  final List<TodayHabit> habits;
  final ValueChanged<int> onToggle;
  final void Function(int habitId, DateTime date) onToggleDate;

  @override
  Widget build(BuildContext context) {
    final pending = habits.where((h) => !h.isCompleted).toList();
    final completed = habits.where((h) => h.isCompleted).toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xxl * 2,
          ),
          children: [
            TodayProgressCard(
              completedCount: completed.length,
              totalCount: habits.length,
            ),
            if (habits.isEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              EmptyState(
                icon: Icons.wb_sunny_outlined,
                title: isToday
                    ? 'Nothing scheduled today'
                    : 'Nothing scheduled on this day',
                message: isToday
                    ? 'Enjoy your rest day — none of your active habits are '
                        'scheduled for today.'
                    : 'None of your active habits were scheduled for '
                        '${DateFormat('EEEE, MMM d').format(date)}.',
                action: OutlinedButton(
                  onPressed: () => context.go(AppRoutes.habits),
                  child: const Text('View all habits'),
                ),
              ),
            ],
            if (pending.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _SectionHeader(
                label: 'To do',
                count: pending.length,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < pending.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                TodayHabitTile(
                  key: ValueKey(pending[i].habit.id),
                  item: pending[i],
                  selectedDate: date,
                  isViewingToday: isToday,
                  onToggle: () => onToggle(pending[i].habit.id),
                  onToggleDate: (day) => onToggleDate(pending[i].habit.id, day),
                  onOpenDetails: () => context.push(
                    AppRoutes.habitDetailPath(pending[i].habit.id),
                  ),
                ),
              ],
            ],
            if (completed.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _SectionHeader(
                label: 'Completed',
                count: completed.length,
                isCompletedSection: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < completed.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                TodayHabitTile(
                  key: ValueKey(completed[i].habit.id),
                  item: completed[i],
                  selectedDate: date,
                  isViewingToday: isToday,
                  onToggle: () => onToggle(completed[i].habit.id),
                  onToggleDate: (day) =>
                      onToggleDate(completed[i].habit.id, day),
                  onOpenDetails: () => context.push(
                    AppRoutes.habitDetailPath(completed[i].habit.id),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.count,
    this.isCompletedSection = false,
  });

  final String label;
  final int count;
  final bool isCompletedSection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: isCompletedSection
                ? colorScheme.onSurfaceVariant
                : colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: isCompletedSection
                ? colorScheme.primaryContainer.withValues(alpha: 0.6)
                : colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}
