import 'package:flutter/material.dart';

import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/core/theming/styles.dart';

/// Header card summarizing habit completion progress for the selected day.
class TodayProgressCard extends StatelessWidget {
  const TodayProgressCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
  });

  final int completedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;
    final allDone = totalCount > 0 && completedCount == totalCount;

    final badgeBackground = allDone
        ? (isDark
            ? AppColors.success.withValues(alpha: 0.22)
            : AppColors.successTint)
        : colorScheme.primaryContainer;
    final badgeForeground = allDone ? AppColors.success : colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      allDone
                          ? 'All habits completed!'
                          : totalCount == 0
                              ? 'Rest day'
                              : '$completedCount of $totalCount completed',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: badgeBackground,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(
                  allDone
                      ? Icons.celebration_rounded
                      : Icons.track_changes_rounded,
                  color: badgeForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: colorScheme.primaryContainer,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.primary,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
