import 'package:flutter/material.dart';

import 'package:habit_tracker/core/icons/habit_icons.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/core/theming/styles.dart';

/// Opens a searchable sheet listing every Material icon.
///
/// Resolves to the chosen icon name, or `null` if dismissed.
Future<String?> showIconPicker(
  BuildContext context, {
  required String selected,
  required int color,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.9,
      child: IconPickerSheet(selected: selected, color: color),
    ),
  );
}

/// Search field plus a lazily built grid of matching icons.
class IconPickerSheet extends StatefulWidget {
  const IconPickerSheet({
    super.key,
    required this.selected,
    required this.color,
  });

  final String selected;

  /// ARGB accent used to highlight the selected icon.
  final int color;

  @override
  State<IconPickerSheet> createState() => _IconPickerSheetState();
}

class _IconPickerSheetState extends State<IconPickerSheet> {
  late List<String> _results = HabitIcons.search('');

  void _onQueryChanged(String query) {
    setState(() => _results = HabitIcons.search(query));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final accent = HabitPalette.toColor(widget.color);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Text(
              'Choose an icon',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: TextField(
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                hintText: 'Search ${HabitIcons.count} icons',
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Text(
                      'No icons match your search.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 64,
                      mainAxisSpacing: AppSpacing.sm,
                      crossAxisSpacing: AppSpacing.sm,
                    ),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final name = _results[index];
                      return _IconCell(
                        name: name,
                        selected: name == widget.selected,
                        accent: accent,
                        onTap: () => Navigator.of(context).pop(name),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _IconCell extends StatelessWidget {
  const _IconCell({
    required this.name,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = HabitIcons.label(name);

    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        selected: selected,
        button: true,
        excludeSemantics: true,
        child: Material(
          color: selected ? accent.withValues(alpha: 0.16) : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
            side: BorderSide(
              color: selected ? accent : colorScheme.outline,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: Icon(
              HabitIcons.resolve(name),
              color: selected ? accent : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
