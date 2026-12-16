import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/routing/routes.dart';

/// Adaptive navigation shell hosting the four primary destinations (Today,
/// Habits, Insights, and Settings) with desktop keyboard shortcuts.
///
/// Uses a bottom [NavigationBar] on compact viewports and a leading
/// [NavigationRail] on wide desktop windows.
///
/// Keyboard shortcuts (active whenever a text field does not hold focus):
/// - `Ctrl+N` / `Cmd+N`: Create a new habit
/// - `Alt+1..4` / `Ctrl+1..4` / `Cmd+1..4`: Switch between Today, Habits,
///   Insights, and Settings
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const double _railBreakpoint = 840;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  bool _isTypingInTextField() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return false;
    return focusContext.widget is EditableText ||
        focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _handleTabShortcut(BuildContext context, int index) {
    if (_isTypingInTextField()) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _onDestinationSelected(index);
  }

  void _handleNewHabitShortcut(BuildContext context) {
    if (_isTypingInTextField()) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    context.push(AppRoutes.newHabit);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final useRail = MediaQuery.sizeOf(context).width >= _railBreakpoint;

    final Widget shellScaffold;
    if (useRail) {
      shellScaffold = Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              backgroundColor: colorScheme.surface,
              indicatorColor: colorScheme.primaryContainer,
              selectedIconTheme: IconThemeData(color: colorScheme.primary),
              unselectedIconTheme: IconThemeData(
                color: colorScheme.onSurfaceVariant,
              ),
              selectedLabelTextStyle: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelTextStyle: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.today_outlined),
                  selectedIcon: Icon(Icons.today_rounded),
                  label: Text('Today'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.checklist_outlined),
                  selectedIcon: Icon(Icons.checklist_rounded),
                  label: Text('Habits'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: Text('Insights'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: Text('Settings'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    } else {
      shellScaffold = Scaffold(
        body: navigationShell,
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colorScheme.outline)),
          ),
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onDestinationSelected,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist_rounded),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Insights',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        ),
      );
    }

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
            _handleNewHabitShortcut(context),
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true): () =>
            _handleNewHabitShortcut(context),
        const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
            _handleTabShortcut(context, 0),
        const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
            _handleTabShortcut(context, 1),
        const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
            _handleTabShortcut(context, 2),
        const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
            _handleTabShortcut(context, 3),
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            _handleTabShortcut(context, 0),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            _handleTabShortcut(context, 1),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            _handleTabShortcut(context, 2),
        const SingleActivator(LogicalKeyboardKey.digit4, control: true): () =>
            _handleTabShortcut(context, 3),
        const SingleActivator(LogicalKeyboardKey.digit1, meta: true): () =>
            _handleTabShortcut(context, 0),
        const SingleActivator(LogicalKeyboardKey.digit2, meta: true): () =>
            _handleTabShortcut(context, 1),
        const SingleActivator(LogicalKeyboardKey.digit3, meta: true): () =>
            _handleTabShortcut(context, 2),
        const SingleActivator(LogicalKeyboardKey.digit4, meta: true): () =>
            _handleTabShortcut(context, 3),
      },
      child: Focus(
        autofocus: true,
        child: shellScaffold,
      ),
    );
  }
}
