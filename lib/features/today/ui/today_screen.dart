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

  static void _triggerHaptic() {
    HapticFeedback.lightImpact().ignore();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayCubit, TodayState>(
      builder: (context, state) {
        final subtitle = switch (state) {
          TodayLoaded(:final date, :final hasActiveHabits)
              when hasActiveHabits =>
            DateFormat('EEEE, MMM d').format(date),
          TodayLoaded() => 'Build lasting habits',
          _ => null,
        };

        return Scaffold(
          appBar: ModernAppBar(
            title: 'Today',
            subtitle: subtitle,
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
            TodayLoaded(:final habits) when habits.isEmpty => EmptyState(
                icon: Icons.wb_sunny_outlined,
                title: 'Nothing scheduled today',
                message: 'Enjoy your rest day — none of your active habits '
                    'are scheduled for today.',
                action: OutlinedButton(
                  onPressed: () => context.go(AppRoutes.habits),
                  child: const Text('View all habits'),
                ),
              ),
            TodayLoaded(:final date, :final habits) => _TodayHabitList(
                date: date,
                habits: habits,
                onToggle: (id) => _toggle(context, id),
              ),
          },
        );
      },
    );
  }
}

class _TodayHabitList extends StatelessWidget {
  const _TodayHabitList({
    required this.date,
    required this.habits,
    required this.onToggle,
  });

  final DateTime date;
  final List<TodayHabit> habits;
  final ValueChanged<int> onToggle;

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
              date: date,
              completedCount: completed.length,
              totalCount: habits.length,
            ),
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
                  onToggle: () => onToggle(pending[i].habit.id),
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
                  onToggle: () => onToggle(completed[i].habit.id),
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
