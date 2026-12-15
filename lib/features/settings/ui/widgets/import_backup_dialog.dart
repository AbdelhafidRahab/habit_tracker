import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/features/settings/data/backup_service.dart';

/// Prompts the user to choose how a validated [BackupBundle] should be applied
/// (merge with current data, replace everything, or cancel).
Future<BackupImportMode?> promptBackupImportMode(
  BuildContext context,
  BackupBundle bundle,
) {
  final exportedText =
      DateFormat('MMM d, yyyy · h:mm a').format(bundle.exportedAt);
  final habitCount = bundle.habits.length;
  final completionCount = bundle.completions.length;
  final habitNoun = habitCount == 1 ? 'habit' : 'habits';
  final completionNoun = completionCount == 1 ? 'check-in' : 'check-ins';

  return showDialog<BackupImportMode>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final colorScheme = theme.colorScheme;

      return AlertDialog(
        title: const Text('Import backup'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Found $habitCount $habitNoun and '
                '$completionCount $completionNoun '
                '(exported $exportedText).',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _ModeOptionCard(
                icon: Icons.merge_rounded,
                title: 'Merge with current data',
                description:
                    'Keeps your current habits and adds missing habits and '
                    'check-ins from the backup.',
                onTap: () =>
                    Navigator.of(dialogContext).pop(BackupImportMode.merge),
              ),
              const SizedBox(height: AppSpacing.sm),
              _ModeOptionCard(
                icon: Icons.restore_rounded,
                title: 'Replace all local data',
                description:
                    'Clears current habits, history, and settings, then '
                    'restores this backup.',
                accentColor: colorScheme.error,
                onTap: () =>
                    Navigator.of(dialogContext).pop(BackupImportMode.replace),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
        ],
      );
    },
  );
}

class _ModeOptionCard extends StatelessWidget {
  const _ModeOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.accentColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final resolvedAccent = accentColor ?? colorScheme.primary;

    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(color: colorScheme.outline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: resolvedAccent),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: accentColor ?? colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
