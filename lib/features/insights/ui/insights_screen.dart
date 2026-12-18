import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/colors.dart';
import 'package:habit_tracker/core/theming/styles.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/core/widgets/modern_app_bar.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/ui/widgets/completion_rate_cards.dart';
import 'package:habit_tracker/features/habits/ui/widgets/habit_avatar.dart';
import 'package:habit_tracker/features/habits/ui/widgets/streak_badge.dart';
import 'package:habit_tracker/features/insights/logic/cubit/insights_cubit.dart';
import 'package:habit_tracker/features/insights/ui/widgets/aggregate_heatmap_card.dart';

/// Overview of completion rates (7 / 30 / 90 days), a 12-week activity
/// heatmap, and active streaks across all habits.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<InsightsCubit>().refreshIfDayChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModernAppBar(
        title: 'Insights',
        subtitle: 'Streaks & 12-week progress',
      ),
      body: BlocBuilder<InsightsCubit, InsightsState>(
        builder: (context, state) => switch (state) {
          InsightsLoading() =>
            const Center(child: CircularProgressIndicator()),
          InsightsFailure(:final message) => EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Something went wrong',
              message: message,
            ),
          InsightsLoaded(:final hasActiveHabits) when !hasActiveHabits =>
            EmptyState(
              icon: Icons.insights_rounded,
              title: 'No insights yet',
              message: 'Create a habit and check it off to see streaks, '
                  'completion rates, and your 12-week heatmap.',
              action: FilledButton.icon(
                onPressed: () => context.push(AppRoutes.newHabit),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create habit'),
              ),
            ),
          InsightsLoaded(:final insights) =>
            _InsightsBody(insights: insights),
        },
      ),
    );
  }
}

class _InsightsBody extends StatelessWidget {
  const _InsightsBody({required this.insights});

  final AggregateInsights insights;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Row(
              children: [
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: AppColors.coral,
                    iconBackground: isDark
                        ? AppColors.coral.withValues(alpha: 0.18)
                        : AppColors.coralTint,
                    label: 'Best active streak',
                    value: '${insights.bestActiveStreak}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.task_alt_rounded,
                    iconColor: colorScheme.primary,
                    iconBackground: colorScheme.primaryContainer,
                    label: 'Total check-ins',
                    value: '${insights.totalCompletions}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Completion rate',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            CompletionRateCards(
              last7Days: insights.last7Days,
              last30Days: insights.last30Days,
              last90Days: insights.last90Days,
            ),
            const SizedBox(height: AppSpacing.md),
            AggregateHeatmapCard(weeks: insights.heatmapWeeks),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Habits breakdown',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < insights.habitSummaries.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              _HabitInsightRow(item: insights.habitSummaries[i]),
            ],
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitInsightRow extends StatelessWidget {
  const _HabitInsightRow({required this.item});

  final HabitInsightItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final rateLabel = item.last30Days.scheduled > 0
        ? '30d: ${item.last30Days.percentage}%'
        : 'None scheduled';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.habitDetailPath(item.habit.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              HabitAvatar(
                iconName: item.habit.icon,
                color: item.habit.color,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$rateLabel · Best streak ${item.streaks.longest}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StreakBadge(streak: item.streaks.current, showZero: true),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
