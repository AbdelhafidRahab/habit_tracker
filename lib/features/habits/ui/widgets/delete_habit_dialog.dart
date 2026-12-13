import 'package:flutter/material.dart';

import 'package:habit_tracker/core/theming/colors.dart';

/// Asks the user to confirm permanently deleting a habit.
///
/// Resolves to `true` only when the user confirms.
Future<bool> confirmDeleteHabit(BuildContext context, String habitName) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete habit?'),
      content: Text(
        '“$habitName” and its entire history will be permanently deleted. '
        'This cannot be undone.\n\n'
        'To hide it but keep its history, archive it instead.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
