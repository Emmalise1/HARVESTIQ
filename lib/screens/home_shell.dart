import 'package:flutter/material.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'calculator/calculator_screen.dart';
import 'dashboard_screen.dart';
import 'more_screen.dart';
import 'plots_screen.dart';
import 'schedule_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.selectTab, required super.child});

  final void Function(int index) selectTab;

  static ShellScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShellScope>();
    assert(scope != null, 'ShellScope is missing in the widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _destinations = [
    (
      key: 'nav.home',
      icon: Icons.dashboard_outlined,
      active: Icons.dashboard_rounded,
    ),
    (
      key: 'nav.plots',
      icon: Icons.grid_view_outlined,
      active: Icons.grid_view_rounded,
    ),
    (
      key: 'nav.schedule',
      icon: Icons.event_note_outlined,
      active: Icons.event_note_rounded,
    ),
    (key: 'nav.more', icon: Icons.menu_rounded, active: Icons.menu_rounded),
  ];

  void _openCalculator() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const CalculatorScreen()));
  }

  Widget _body() {
    switch (_index) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const PlotsScreen();
      case 2:
        return const ScheduleScreen();
      default:
        return const MoreScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final media = MediaQuery.of(context);
    final wide = media.size.width >= 900;

    if (wide) {
      return Scaffold(
        body: ShellScope(
          selectTab: (index) => setState(() => _index = index),
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: (value) {
                  if (value == 2) {
                    _openCalculator();
                    return;
                  }
                  setState(() => _index = value);
                },
                labelType: NavigationRailLabelType.all,
                leading: const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpace.lg),
                  child: Icon(
                    Icons.eco_rounded,
                    color: AppColors.forest,
                    size: 28,
                  ),
                ),
                trailing: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.lg,
                  ),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.forest,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.lg,
                        vertical: AppSpace.md,
                      ),
                    ),
                    onPressed: _openCalculator,
                    icon: const Icon(Icons.calculate_outlined, size: 20),
                    label: Text(strings.t('nav.calculate')),
                  ),
                ),
                destinations: [
                  for (final destination in _destinations)
                    NavigationRailDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(destination.active),
                      label: Text(strings.t(destination.key)),
                    ),
                ],
              ),
              const VerticalDivider(width: 1, color: AppColors.divider),
              Expanded(child: _body()),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: ShellScope(
        selectTab: (index) => setState(() => _index = index),
        child: IndexedStack(
          index: _index,
          children: const [
            DashboardScreen(),
            PlotsScreen(),
            ScheduleScreen(),
            MoreScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _BottomBar(
        index: _index,
        onSelect: (value) => setState(() => _index = value),
        onCalculate: _openCalculator,
        labels: [
          strings.t(_destinations[0].key),
          strings.t(_destinations[1].key),
          strings.t('nav.calculate'),
          strings.t(_destinations[2].key),
          strings.t(_destinations[3].key),
        ],
        icons: _destinations,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.onSelect,
    required this.onCalculate,
    required this.labels,
    required this.icons,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onCalculate;
  final List<String> labels;
  final List<({String key, IconData icon, IconData active})> icons;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 66),
          child: Row(
            children: [
              _BarItem(
                label: labels[0],
                icon: icons[0].icon,
                activeIcon: icons[0].active,
                selected: index == 0,
                onTap: () => onSelect(0),
              ),
              _BarItem(
                label: labels[1],
                icon: icons[1].icon,
                activeIcon: icons[1].active,
                selected: index == 1,
                onTap: () => onSelect(1),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  heightFactor: 1,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onCalculate,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpace.xs,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.lime,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.forest.withValues(
                                    alpha: 0.18,
                                  ),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.calculate_outlined,
                              color: AppColors.forest,
                              size: 25,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            labels[2],
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.forest,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _BarItem(
                label: labels[3],
                icon: icons[2].icon,
                activeIcon: icons[2].active,
                selected: index == 2,
                onTap: () => onSelect(2),
              ),
              _BarItem(
                label: labels[4],
                icon: icons[3].icon,
                activeIcon: icons[3].active,
                selected: index == 3,
                onTap: () => onSelect(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected ? AppColors.forest : AppColors.tertiary;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? activeIcon : icon, color: color, size: 23),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
