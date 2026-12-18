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
    final completedCount = habits.where((h) => h.isCompleted).length;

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
              completedCount: completedCount,
              totalCount: habits.length,
            ),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < habits.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              TodayHabitTile(
                key: ValueKey(habits[i].habit.id),
                item: habits[i],
                onToggle: () => onToggle(habits[i].habit.id),
                onOpenDetails: () => context.push(
                  AppRoutes.habitDetailPath(habits[i].habit.id),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
