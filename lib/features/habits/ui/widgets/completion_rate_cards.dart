import 'package:flutter/material.dart';

import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';

/// Side-by-side 7-day, 30-day, and 90-day scheduled completion-rate cards.
class CompletionRateCards extends StatelessWidget {
  const CompletionRateCards({
    super.key,
    required this.last7Days,
    required this.last30Days,
    required this.last90Days,
    this.accentColor,
  });

  final CompletionWindow last7Days;
  final CompletionWindow last30Days;
  final CompletionWindow last90Days;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final resolvedAccent = accentColor ?? Theme.of(context).colorScheme.primary;

    return Row(
      children: [
        Expanded(
          child: _RateCard(
            label: '7 days',
            window: last7Days,
            accentColor: resolvedAccent,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _RateCard(
            label: '30 days',
            window: last30Days,
            accentColor: resolvedAccent,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _RateCard(
            label: '90 days',
            window: last90Days,
            accentColor: resolvedAccent,
          ),
        ),
      ],
    );
  }
}

class _RateCard extends StatelessWidget {
  const _RateCard({
    required this.label,
    required this.window,
    required this.accentColor,
  });

  final String label;
  final CompletionWindow window;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final hasScheduled = window.scheduled > 0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            hasScheduled ? '${window.percentage}%' : '—',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hasScheduled
                ? '${window.completed} of ${window.scheduled}'
                : 'None scheduled',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: window.rate,
              minHeight: 6,
              backgroundColor: accentColor.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
        ],
      ),
    );
  }
}
