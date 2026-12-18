import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/core/widgets/modern_app_bar.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_list_cubit.dart';
import 'package:habit_tracker/features/habits/ui/widgets/delete_habit_dialog.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_list_tile.dart';

/// All active habits, regardless of which days they are scheduled on.
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HabitListCubit, HabitListState>(
      builder: (context, state) {
        final subtitle = switch (state) {
          HabitListLoaded(:final habits) when habits.isEmpty =>
            'Create your first routine',
          HabitListLoaded(:final habits) when habits.length == 1 =>
            '1 active habit',
          HabitListLoaded(:final habits) => '${habits.length} active habits',
          _ => null,
        };

        return Scaffold(
          appBar: ModernAppBar(
            title: 'Habits',
            subtitle: subtitle,
            actions: [
              AppBarActionChip(
                icon: Icons.inventory_2_outlined,
                tooltip: 'Archived habits',
                onPressed: () => context.push(AppRoutes.archivedHabits),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            heroTag: 'habits_fab',
            tooltip: 'New habit',
            onPressed: () => context.push(AppRoutes.newHabit),
            child: const Icon(Icons.add_rounded),
          ),
          body: switch (state) {
            HabitListLoading() =>
              const Center(child: CircularProgressIndicator()),
            HabitListFailure(:final message) => EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Something went wrong',
                message: message,
              ),
            HabitListLoaded(:final habits) when habits.isEmpty => EmptyState(
                icon: Icons.checklist_rounded,
                title: 'No habits yet',
                message: 'Create your first habit to start building a routine.',
                action: FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.newHabit),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ),
            HabitListLoaded(:final habits, :final streaksByHabitId) =>
              _ActiveHabitList(
                habits: habits,
                streaksByHabitId: streaksByHabitId,
              ),
          },
        );
      },
    );
  }
}

class _ActiveHabitList extends StatelessWidget {
  const _ActiveHabitList({
    required this.habits,
    required this.streaksByHabitId,
  });

  final List<Habit> habits;
  final Map<int, int> streaksByHabitId;

  Future<void> _archive(BuildContext context, Habit habit) async {
    final cubit = context.read<HabitListCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final archived = await cubit.archive(habit.id);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        archived
            ? SnackBar(
                content: Text('Archived “${habit.name}”'),
                persist: false,
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () => cubit.restore(habit.id),
                ),
              )
            : const SnackBar(content: Text('Could not archive this habit.')),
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
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            // Keep the last row clear of the floating action button.
            AppSpacing.xxl * 2,
          ),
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
                  label: 'Archive',
                  icon: Icons.archive_rounded,
                  onSelected: () => _archive(context, habit),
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
