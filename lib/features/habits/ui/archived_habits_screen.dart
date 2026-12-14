import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_list_cubit.dart';
import 'package:habit_tracker/features/habits/ui/widgets/delete_habit_dialog.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_list_tile.dart';

/// Archived habits — hidden from daily views but with history preserved.
class ArchivedHabitsScreen extends StatelessWidget {
  const ArchivedHabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Archived habits')),
      body: BlocBuilder<HabitListCubit, HabitListState>(
        builder: (context, state) => switch (state) {
          HabitListLoading() =>
            const Center(child: CircularProgressIndicator()),
          HabitListFailure(:final message) => EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Something went wrong',
              message: message,
            ),
          HabitListLoaded(:final habits) when habits.isEmpty =>
            const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Nothing archived',
              message: 'Archived habits keep their history and can be '
                  'restored at any time.',
            ),
          HabitListLoaded(:final habits, :final streaksByHabitId) =>
            _ArchivedHabitList(
              habits: habits,
              streaksByHabitId: streaksByHabitId,
            ),
        },
      ),
    );
  }
}

class _ArchivedHabitList extends StatelessWidget {
  const _ArchivedHabitList({
    required this.habits,
    required this.streaksByHabitId,
  });

  final List<Habit> habits;
  final Map<int, int> streaksByHabitId;

  Future<void> _restore(BuildContext context, Habit habit) async {
    final cubit = context.read<HabitListCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final restored = await cubit.restore(habit.id);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            restored
                ? 'Restored “${habit.name}”'
                : 'Could not restore this habit.',
          ),
        ),
      );
  }

  Future<void> _delete(BuildContext context, Habit habit) async {
    final cubit = context.read<HabitListCubit>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirmDeleteHabit(context, habit.name)) return;

    final deleted = await cubit.delete(habit.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            deleted
                ? 'Deleted “${habit.name}”'
                : 'Could not delete this habit.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: habits.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final habit = habits[index];
            return HabitListTile(
              key: ValueKey(habit.id),
              habit: habit,
              streak: streaksByHabitId[habit.id] ?? 0,
              onTap: () => context.push(AppRoutes.habitDetailPath(habit.id)),
              actions: [
                HabitMenuAction(
                  label: 'Edit',
                  icon: Icons.edit_rounded,
                  onSelected: () =>
                      context.push(AppRoutes.editHabitPath(habit.id)),
                ),
                HabitMenuAction(
                  label: 'Restore',
                  icon: Icons.unarchive_rounded,
                  onSelected: () => _restore(context, habit),
                ),
                HabitMenuAction(
                  label: 'Delete',
                  icon: Icons.delete_forever_rounded,
                  isDestructive: true,
                  onSelected: () => _delete(context, habit),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
