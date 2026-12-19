import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/logic/app_preferences_cubit.dart';
import 'package:habit_tracker/core/helpers/constants.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/core/widgets/modern_app_bar.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/ui/widgets/weekday_selector.dart';
import 'package:habit_tracker/features/settings/data/backup_service.dart';
import 'package:habit_tracker/features/settings/ui/widgets/import_backup_dialog.dart';

/// User preferences for appearance, calendar week start, weekend days, and
/// offline JSON backup export/import.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _backupBusy = false;

  Future<void> _exportBackup() async {
    if (_backupBusy) return;
    final messenger = ScaffoldMessenger.of(context);
    final action = await showModalBottomSheet<_BackupExportAction>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final colorScheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Export backup',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Choose whether to save the JSON file on this device or '
                  'share it with another app.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: Icon(
                    Icons.save_alt_rounded,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Save to device'),
                  subtitle: const Text(
                    'Pick a folder and save the backup JSON file locally.',
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_BackupExportAction.save),
                ),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: Icon(
                    Icons.share_rounded,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Share backup'),
                  subtitle: const Text(
                    'Send the JSON file via email, messaging, or cloud apps.',
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_BackupExportAction.share),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (action == null || !mounted) return;
    setState(() => _backupBusy = true);
    try {
      final service = getIt<BackupService>();
      final ok = action == _BackupExportAction.save
          ? await service.saveBackupToDevice()
          : await service.shareBackup();
      if (ok) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                action == _BackupExportAction.save
                    ? 'Backup saved to device.'
                    : 'Backup ready to share.',
              ),
            ),
          );
      }
    } on MissingPluginException {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Please stop and rebuild the app (flutter run) to enable saving.',
            ),
          ),
        );
    } on PlatformException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error.message?.isNotEmpty == true
                  ? 'Could not save backup: ${error.message}'
                  : 'Could not save backup.',
            ),
          ),
        );
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              action == _BackupExportAction.save
                  ? 'Could not save backup.'
                  : 'Could not share backup.',
            ),
          ),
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
        subtitle: 'Appearance, calendar & backup',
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
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: DateTime.saturday,
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Sat', maxLines: 1),
                              ),
                            ),
                            ButtonSegment(
                              value: DateTime.sunday,
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Sun', maxLines: 1),
                              ),
                            ),
                            ButtonSegment(
                              value: DateTime.monday,
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Mon', maxLines: 1),
                              ),
                            ),
                          ],
                          selected: {prefs.firstDayOfWeek},
                          onSelectionChanged: (selection) =>
                              cubit.setFirstDayOfWeek(selection.first),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const Divider(height: 1),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Weekend days',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Updates Weekdays & Weekends presets everywhere.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      WeekdaySelector(
                        mask: prefs.weekendMask,
                        firstDayOfWeek: prefs.firstDayOfWeek,
                        activeColor: colorScheme.primary,
                        onDayToggled: (weekday) {
                          final bit = Schedule.fromDays([weekday]);
                          final next = prefs.weekendMask ^ bit;
                          if (next > 0 && next < Schedule.everyDay) {
                            cubit.setWeekendMask(next);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Weekends: ${_formatDaysList(prefs.weekendMask)} · '
                        'Weekdays: ${_formatDaysList(prefs.weekdaysMask)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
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
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

enum _BackupExportAction { save, share }

String _formatDaysList(int mask) {
  const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return Schedule.activeDays(mask).map((d) => dayNames[d - 1]).join(', ');
}
