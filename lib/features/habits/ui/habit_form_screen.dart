import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/logic/app_preferences_cubit.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_form_cubit.dart';
import 'package:habit_tracker/features/habits/ui/widgets/delete_habit_dialog.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_avatar.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_color_picker.dart';
import 'package:habit_tracker/features/habits/ui/widgets/icon_picker_sheet.dart';
import 'package:habit_tracker/features/habits/ui/widgets/weekday_selector.dart';

/// Create or edit a habit: name, icon, color, weekly schedule, and optional
/// local reminder time.
class HabitFormScreen extends StatelessWidget {
  const HabitFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HabitFormCubit, HabitFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStatusChanged,
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(state.isEditing ? 'Edit habit' : 'New habit'),
            actions: [
              if (state.isEditing && state.status != HabitFormStatus.notFound)
                _HabitActionsMenu(state: state),
            ],
          ),
          body: switch (state.status) {
            HabitFormStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            HabitFormStatus.notFound => const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Habit not found',
                message: 'This habit may have been deleted.',
              ),
            _ => _HabitFormBody(initialName: state.name),
          },
        );
      },
    );
  }

  void _onStatusChanged(BuildContext context, HabitFormState state) {
    final messenger = ScaffoldMessenger.of(context);
    switch (state.status) {
      case HabitFormStatus.saved:
        final color = Theme.of(context).colorScheme.primary;
        final label = state.isEditing ? 'Habit updated' : 'Habit created';
        _close(context);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: color, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(label)),
                ],
              ),
            ),
          );
      case HabitFormStatus.archived:
        _close(context);
        messenger.showSnackBar(
          SnackBar(content: Text('Archived “${state.name.trim()}”')),
        );
      case HabitFormStatus.deleted:
        _close(context);
        messenger.showSnackBar(
          SnackBar(content: Text('Deleted “${state.name.trim()}”')),
        );
      case HabitFormStatus.failure:
        final message = state.errorMessage;
        if (message != null) {
          messenger.showSnackBar(SnackBar(content: Text(message)));
        }
      case HabitFormStatus.loading:
      case HabitFormStatus.ready:
      case HabitFormStatus.saving:
      case HabitFormStatus.notFound:
        break;
    }
  }

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.today);
    }
  }
}

enum _HabitAction { archive, restore, delete }

class _HabitActionsMenu extends StatelessWidget {
  const _HabitActionsMenu({required this.state});

  final HabitFormState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HabitFormCubit>();
    final errorColor = Theme.of(context).colorScheme.error;

    return PopupMenuButton<_HabitAction>(
      tooltip: 'More actions',
      enabled: !state.isBusy,
      onSelected: (action) async {
        switch (action) {
          case _HabitAction.archive:
            await cubit.archive();
          case _HabitAction.restore:
            await cubit.restore();
          case _HabitAction.delete:
            final confirmed = await confirmDeleteHabit(
              context,
              state.name.trim(),
            );
            if (confirmed) await cubit.delete();
        }
      },
      itemBuilder: (context) => [
        if (state.isArchived)
          const PopupMenuItem(
            value: _HabitAction.restore,
            child: ListTile(
              leading: Icon(Icons.unarchive_rounded),
              title: Text('Restore'),
              contentPadding: EdgeInsets.zero,
            ),
          )
        else
          const PopupMenuItem(
            value: _HabitAction.archive,
            child: ListTile(
              leading: Icon(Icons.archive_rounded),
              title: Text('Archive'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        PopupMenuItem(
          value: _HabitAction.delete,
          child: ListTile(
            leading: Icon(Icons.delete_forever_rounded, color: errorColor),
            title: Text('Delete', style: TextStyle(color: errorColor)),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

class _HabitFormBody extends StatefulWidget {
  const _HabitFormBody({required this.initialName});

  final String initialName;

  @override
  State<_HabitFormBody> createState() => _HabitFormBodyState();
}

class _HabitFormBodyState extends State<_HabitFormBody> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickIcon(HabitFormState state) async {
    final cubit = context.read<HabitFormCubit>();
    final iconName = await showIconPicker(
      context,
      selected: state.iconName,
      color: state.color,
    );
    if (iconName != null) cubit.iconChanged(iconName);
  }

  Future<void> _toggleReminder(bool enabled) async {
    final cubit = context.read<HabitFormCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await cubit.setReminderEnabled(enabled);
    if (!ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Notification permission was denied. Enable notifications in '
              'system settings to use reminders.',
            ),
          ),
        );
    }
  }

  Future<void> _pickReminderTime(int currentMinutes) async {
    final cubit = context.read<HabitFormCubit>();
    final picked = await showTimePicker(
      context: context,
      initialTime: ReminderTime.toTimeOfDay(currentMinutes),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      cubit.reminderTimeChanged(ReminderTime.fromTimeOfDay(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HabitFormCubit>();
    final state = context.watch<HabitFormCubit>().state;
    final prefs = context.watch<AppPreferencesCubit?>()?.state;
    final firstDayOfWeek = prefs?.firstDayOfWeek ?? WeekdayOrder.defaultFirstDay;
    final weekendMask = prefs?.weekendMask ?? Schedule.weekends;
    final weekdaysMask = prefs?.weekdaysMask ?? Schedule.weekdays;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final accent = HabitPalette.toColor(state.color);

    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (state.isArchived) ...[
                    const _ArchivedBanner(),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  Center(
                    child: Semantics(
                      button: true,
                      label: 'Change icon',
                      child: InkWell(
                        onTap: () => _pickIcon(state),
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        child: HabitAvatar(
                          iconName: state.iconName,
                          color: state.color,
                          size: 88,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _pickIcon(state),
                      icon: const Icon(Icons.grid_view_rounded, size: 18),
                      label: const Text('Change icon'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _nameController,
                    autofocus: !state.isEditing,
                    maxLength: HabitFormState.maxNameLength,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onChanged: cubit.nameChanged,
                    onSubmitted: (_) => cubit.save(),
                    decoration: InputDecoration(
                      labelText: 'Name',
                      hintText: 'e.g. Drink water, Read 20 pages',
                      errorText: state.showValidation ? state.nameError : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _SectionTitle('Color'),
                  const SizedBox(height: AppSpacing.md),
                  HabitColorPicker(
                    selected: state.color,
                    onSelected: cubit.colorChanged,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const _SectionTitle('Schedule'),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _scheduleSummary(
                      state.scheduleMask,
                      weekendMask: weekendMask,
                    ),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SchedulePresets(
                    mask: state.scheduleMask,
                    weekdaysMask: weekdaysMask,
                    weekendMask: weekendMask,
                    onSelected: cubit.scheduleChanged,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  WeekdaySelector(
                    mask: state.scheduleMask,
                    activeColor: accent,
                    firstDayOfWeek: firstDayOfWeek,
                    onDayToggled: cubit.dayToggled,
                  ),
                  if (state.showValidation && state.scheduleError != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      state.scheduleError!,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  const _SectionTitle('Reminder'),
                  const SizedBox(height: AppSpacing.sm),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Remind me on scheduled days'),
                          subtitle: Text(
                            state.reminderMinutes != null
                                ? 'Notifies at '
                                    '${ReminderTime.format(state.reminderMinutes!)}'
                                : 'Off',
                          ),
                          value: state.hasReminder,
                          onChanged: _toggleReminder,
                        ),
                        if (state.reminderMinutes != null) ...[
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.schedule_rounded),
                            title: const Text('Reminder time'),
                            trailing: Text(
                              ReminderTime.format(state.reminderMinutes!),
                              style: textTheme.titleSmall?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onTap: () =>
                                _pickReminderTime(state.reminderMinutes!),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: state.isBusy ? null : cubit.save,
                  child: state.status == HabitFormStatus.saving
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onPrimary,
                          ),
                        )
                      : Text(state.isEditing ? 'Save changes' : 'Create habit'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _scheduleSummary(int mask, {required int weekendMask}) {
    final count = Schedule.activeDayCount(mask);
    if (count == 0) return 'No days selected';
    if (count == 7) return 'Every day';
    final perWeek = count == 1 ? '1 day a week' : '$count days a week';
    return '${Schedule.label(mask, weekendMask: weekendMask)} · $perWeek';
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _SchedulePresets extends StatelessWidget {
  const _SchedulePresets({
    required this.mask,
    required this.weekdaysMask,
    required this.weekendMask,
    required this.onSelected,
  });

  final int mask;
  final int weekdaysMask;
  final int weekendMask;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final presets = <String, int>{
      'Every day': Schedule.everyDay,
      'Weekdays': weekdaysMask,
      'Weekends': weekendMask,
    };

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final preset in presets.entries)
          ChoiceChip(
            label: Text(preset.key),
            selected: mask == preset.value,
            onSelected: (_) => onSelected(preset.value),
          ),
      ],
    );
  }
}

class _ArchivedBanner extends StatelessWidget {
  const _ArchivedBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.amber.withValues(alpha: 0.18)
            : AppColors.amberTint,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: [
          const Icon(Icons.archive_rounded, color: AppColors.amber),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'This habit is archived. Restore it from the menu to see it '
              'on your Today list again.',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
