import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/logic/app_preferences_cubit.dart';
import 'package:habit_tracker/core/helpers/constants.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/core/widgets/modern_app_bar.dart';
import 'package:habit_tracker/features/settings/data/backup_service.dart';
import 'package:habit_tracker/features/settings/ui/widgets/import_backup_dialog.dart';

/// User preferences for appearance, calendar week start, daily reminders, and
/// offline JSON backup export/import.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _backupBusy = false;

  Future<void> _toggleDailyReminder(bool enabled) async {
    final cubit = context.read<AppPreferencesCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final granted = await cubit.setDailyReminderEnabled(enabled);
    if (!granted) {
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

  Future<void> _pickDailyReminderTime(int currentMinutes) async {
    final cubit = context.read<AppPreferencesCubit>();
    final picked = await showTimePicker(
      context: context,
      initialTime: ReminderTime.toTimeOfDay(currentMinutes),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      await cubit.setDailyReminderMinutes(ReminderTime.fromTimeOfDay(picked));
    }
  }

  Future<void> _exportBackup() async {
    if (_backupBusy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _backupBusy = true);
    try {
      final exported = await getIt<BackupService>().exportToUserFile();
      if (exported) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Backup exported.')),
          );
      }
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not export backup.')),
        );
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _importBackup() async {
    if (_backupBusy) return;
    final messenger = ScaffoldMessenger.of(context);
    final backupService = getIt<BackupService>();

    setState(() => _backupBusy = true);
    try {
      final bundle = await backupService.pickAndValidateBackupFile();
      if (bundle == null || !mounted) return;

      final mode = await promptBackupImportMode(context, bundle);
      if (mode == null) return;

      final report = await backupService.applyBackup(bundle, mode: mode);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              mode == BackupImportMode.replace
                  ? 'Restored ${report.habitsImported} habits and '
                      '${report.completionsImported} check-ins.'
                  : 'Merged ${report.habitsImported} new habits and '
                      '${report.completionsImported} check-ins.',
            ),
          ),
        );
    } on BackupFormatException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not import backup file.')),
        );
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<AppPreferencesCubit>().state;
    final cubit = context.read<AppPreferencesCubit>();
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: const ModernAppBar(
        title: 'Settings',
        subtitle: 'Appearance, reminders & backup',
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const _SettingsHeader('Appearance'),
              const SizedBox(height: AppSpacing.sm),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_rounded),
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_rounded),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_rounded),
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {prefs.themeMode},
                          onSelectionChanged: (selection) =>
                              cubit.setThemeMode(selection.first),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Accent color',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _AccentColorSwatches(
                        selected: prefs.accentColor,
                        onSelected: cubit.setAccentColor,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SettingsHeader('Calendar'),
              const SizedBox(height: AppSpacing.sm),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'First day of the week',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Updates calendar heatmaps and schedule pickers.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                              value: DateTime.monday,
                              label: Text('Monday'),
                            ),
                            ButtonSegment(
                              value: DateTime.sunday,
                              label: Text('Sunday'),
                            ),
                          ],
                          selected: {prefs.firstDayOfWeek},
                          onSelectionChanged: (selection) =>
                              cubit.setFirstDayOfWeek(selection.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SettingsHeader('Reminders'),
              const SizedBox(height: AppSpacing.sm),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Daily check-in reminder'),
                      subtitle: const Text(
                        'On-device reminder to review your habits for today.',
                      ),
                      value: prefs.dailyReminderEnabled,
                      onChanged: _toggleDailyReminder,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      enabled: prefs.dailyReminderEnabled,
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Daily reminder time'),
                      trailing: Text(
                        ReminderTime.format(prefs.dailyReminderMinutes),
                        style: textTheme.titleSmall?.copyWith(
                          color: prefs.dailyReminderEnabled
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () =>
                          _pickDailyReminderTime(prefs.dailyReminderMinutes),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SettingsHeader('Data & backup'),
              const SizedBox(height: AppSpacing.sm),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      enabled: !_backupBusy,
                      leading: const Icon(Icons.upload_file_rounded),
                      title: const Text('Export backup (JSON)'),
                      subtitle: const Text(
                        'Save or share a portable copy of all habits and '
                        'check-ins.',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _exportBackup,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      enabled: !_backupBusy,
                      leading: const Icon(Icons.download_rounded),
                      title: const Text('Import backup (JSON)'),
                      subtitle: const Text(
                        'Merge or restore habits and streaks from a backup '
                        'file.',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _importBackup,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SettingsHeader('Library & about'),
              const SizedBox(height: AppSpacing.sm),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: const Text('Archived habits'),
                      subtitle: const Text(
                        'View, restore, or delete archived habits.',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.archivedHabits),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: const Text('Open-source licenses'),
                      subtitle: const Text(
                        'Third-party packages and bundled font attributions.',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: AppConstants.appName,
                        applicationVersion: AppConstants.appVersion,
                      ),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.verified_user_outlined),
                      title: Text(AppConstants.appName),
                      subtitle: Text(
                        'Version ${AppConstants.appVersion} · '
                        '100% offline · MIT License',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _AccentColorSwatches extends StatelessWidget {
  const _AccentColorSwatches({
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const choices = AppTheme.accentChoices;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < choices.length; i++)
          _AccentDot(
            argb: choices[i],
            selected: choices[i] == selected,
            label: '${HabitPalette.nameOf(choices[i])} theme accent',
            onTap: () => onSelected(choices[i]),
          ),
      ],
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({
    required this.argb,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final int argb;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(argb);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: label,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: Tooltip(
        message: HabitPalette.nameOf(argb),
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 160),
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? color : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
