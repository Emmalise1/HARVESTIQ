import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/charts.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import 'calculation_history_screen.dart';
import 'calculator/calculator_screen.dart';
import 'home_shell.dart';
import 'library/fertiliser_library_screen.dart';
import 'plot_form_screen.dart';
import 'record_application_screen.dart';
import 'results_screen.dart';
import 'schedule_screen.dart';
import 'seasons_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _greeting(Strings strings) {
    final hour = DateTime.now().hour;
    if (hour < 12) return strings.t('dashboard.greeting.morning');
    if (hour < 17) return strings.t('dashboard.greeting.afternoon');
    return strings.t('dashboard.greeting.evening');
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    final upcoming = state.upcomingEntries.take(3).toList();
    final recent = state.recentCalculations.take(3).toList();
    final seasons = state.seasonHistory;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async => state.syncNow(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.xxl,
            ),
            children: [
              _Header(
                strings: strings,
                greeting: _greeting(strings),
                name: state.user?.name ?? '',
              ),
              const SizedBox(height: AppSpace.xl),
              _HeroCard(strings: strings),
              const SizedBox(height: AppSpace.xl),
              _SectionTitle(title: strings.t('dashboard.overview.plots')),
              const SizedBox(height: AppSpace.md),
              _OverviewGrid(state: state, strings: strings),
              const SizedBox(height: AppSpace.xl),
              SectionHeader(
                title: strings.t('dashboard.upcoming.title'),
                actionLabel: strings.t('common.viewAll'),
                onAction: () => ShellScope.of(context).selectTab(2),
              ),
              if (upcoming.isEmpty)
                EmptyState(
                  title: strings.t('dashboard.upcoming.empty.title'),
                  body: strings.t('dashboard.upcoming.empty.body'),
                  icon: Icons.event_available_rounded,
                  actionLabel: strings.t('dashboard.quick.calculate'),
                  onAction: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CalculatorScreen()),
                  ),
                )
              else
                Column(
                  children: [
                    for (final entry in upcoming)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: ApplicationScheduleItem(entry: entry),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpace.lg),
              SectionHeader(
                title: strings.t('dashboard.recent.title'),
                actionLabel: recent.isEmpty
                    ? null
                    : strings.t('common.viewAll'),
                onAction: recent.isEmpty
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CalculationHistoryScreen(),
                        ),
                      ),
              ),
              if (recent.isEmpty)
                EmptyState(
                  title: strings.t('dashboard.recent.empty.title'),
                  body: strings.t('dashboard.recent.empty.body'),
                  icon: Icons.calculate_rounded,
                )
              else
                Column(
                  children: [
                    for (final calculation in recent)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: CalculationTile(calculation: calculation),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpace.lg),
              SectionHeader(title: strings.t('dashboard.season.title')),
              _SeasonCard(strings: strings, seasons: seasons, state: state),
              const SizedBox(height: AppSpace.xl),
              SectionHeader(title: strings.t('dashboard.quick.title')),
              _QuickActions(strings: strings, state: state),
              const SizedBox(height: AppSpace.xl),
              Text(
                strings.t('settings.about.body'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleMedium);
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.strings,
    required this.greeting,
    required this.name,
  });

  final Strings strings;
  final String greeting;
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = name.trim().isEmpty
        ? 'F'
        : (name.trim().split(RegExp(r'\s+')).length > 1
              ? name
                    .trim()
                    .split(RegExp(r'\s+'))
                    .map((p) => p[0])
                    .take(2)
                    .join()
                    .toUpperCase()
              : name.trim().substring(0, 1).toUpperCase());
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting,',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              Text(
                name.isEmpty ? 'Farmer' : name,
                style: theme.textTheme.headlineSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: strings.t('notifications.title'),
          onPressed: () => ShellScope.of(context).selectTab(2),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        IconButton(
          tooltip: strings.t('settings.title'),
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          icon: const Icon(Icons.tune_rounded),
        ),
        const SizedBox(width: AppSpace.xs),
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.forest,
          child: Text(
            initials,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
              fontFamily: 'Manrope',
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.strings});

  final Strings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/field.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.forest, AppColors.leafDark],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.midnight.withValues(alpha: 0.92),
                      AppColors.midnight.withValues(alpha: 0.35),
                    ],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 320),
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SeedlingMark(
                      size: 44,
                      markColor: AppColors.lime,
                      background: AppColors.white,
                      showBackground: false,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: AppSpace.xxl),
                        Text(
                          strings.t('dashboard.hero.title'),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpace.sm),
                        Text(
                          strings.t('dashboard.hero.body'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.85),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppSpace.lg),
                        Row(
                          children: [
                            Expanded(
                              child: PrimaryButton(
                                label: strings.t('dashboard.hero.primary'),
                                icon: Icons.calculate_outlined,
                                color: AppColors.lime,
                                foreground: AppColors.forest,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CalculatorScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpace.md),
                            Expanded(
                              child: SecondaryButton(
                                label: strings.t('dashboard.hero.secondary'),
                                foreground: AppColors.white,
                                onPressed: () =>
                                    ShellScope.of(context).selectTab(1),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid({required this.state, required this.strings});

  final AppState state;
  final Strings strings;

  @override
  Widget build(BuildContext context) {
    final plots = state.activePlots;
    final area = state.totalAreaHectares;
    final plans = state.activePlanCount;
    final upcoming = state.upcomingEntries.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - AppSpace.md) / 2;
        return Wrap(
          spacing: AppSpace.md,
          runSpacing: AppSpace.md,
          children: [
            SizedBox(
              width: width,
              child: MetricCard(
                label: strings.t('dashboard.overview.plots'),
                value: '${plots.length}',
                icon: Icons.grid_view_rounded,
                caption: plots.isEmpty
                    ? strings.t('empty.state.default')
                    : plots.map((p) => p.name).take(2).join(', '),
              ),
            ),
            SizedBox(
              width: width,
              child: MetricCard(
                label: strings.t('dashboard.overview.area'),
                value: Formatters.hectares(area),
                icon: Icons.straighten_rounded,
                caption: UnitLabels.areaLong[state.settings.areaUnit] ?? '',
                accent: AppColors.terracotta,
              ),
            ),
            SizedBox(
              width: width,
              child: MetricCard(
                label: strings.t('dashboard.overview.plans'),
                value: '$plans',
                icon: Icons.assignment_outlined,
                accent: AppColors.leaf,
              ),
            ),
            SizedBox(
              width: width,
              child: MetricCard(
                label: strings.t('dashboard.overview.applications'),
                value: '$upcoming',
                icon: Icons.event_available_rounded,
                accent: AppColors.info,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({
    required this.strings,
    required this.seasons,
    required this.state,
  });

  final Strings strings;
  final List<SeasonRecord> seasons;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (seasons.isEmpty) {
      return EmptyState(
        title: strings.t('dashboard.season.empty.title'),
        body: strings.t('dashboard.season.empty.body'),
        icon: Icons.bar_chart_rounded,
      );
    }
    final ordered = seasons.reversed.take(4).toList().reversed.toList();
    final planned = ordered.map((s) => s.plannedSpend ?? 0).toList();
    final actual = ordered.map((s) => s.actualSpend ?? 0).toList();
    final totalPlanned = planned.fold<double>(0, (sum, value) => sum + value);
    final totalActual = actual.fold<double>(0, (sum, value) => sum + value);
    final latestYield = state.yieldPerHectare(ordered.last);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.t('dashboard.season.planned'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
              Text(
                Formatters.currency(totalPlanned, state.settings.currency),
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.t('dashboard.season.actual'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
              Text(
                Formatters.currency(totalActual, state.settings.currency),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.terracotta,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          GroupedBarChart(
            series: [
              for (final season in ordered)
                BarGroup(
                  title: season.name,
                  values: [season.plannedSpend ?? 0, season.actualSpend ?? 0],
                  labels: [
                    '${strings.t('seasons.chart.planned')}: ${Formatters.currency(season.plannedSpend ?? 0, state.settings.currency)}',
                    '${strings.t('seasons.chart.actual')}: ${Formatters.currency(season.actualSpend ?? 0, state.settings.currency)}',
                  ],
                ),
            ],
            legend: [
              ChartLegendItem(
                label: strings.t('seasons.chart.planned'),
                color: AppColors.leaf,
              ),
              ChartLegendItem(
                label: strings.t('seasons.chart.actual'),
                color: AppColors.terracotta,
              ),
            ],
          ),
          if (latestYield != null) ...[
            const SizedBox(height: AppSpace.lg),
            KeyValueRow(
              label: strings.t('dashboard.season.yield'),
              value:
                  '${Formatters.number(latestYield, decimals: 0)} ${state.yieldUnitLabel(ordered.last)}/ha',
              emphasised: true,
            ),
          ],
          const SizedBox(height: AppSpace.sm),
          Text(
            strings.t('seasons.note'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.strings, required this.state});

  final Strings strings;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final actions = <(String, IconData, VoidCallback)>[
      (
        strings.t('dashboard.quick.calculate'),
        Icons.calculate_outlined,
        () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const CalculatorScreen())),
      ),
      (
        strings.t('dashboard.quick.plot'),
        Icons.add_location_alt_outlined,
        () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const PlotFormScreen())),
      ),
      (
        strings.t('dashboard.quick.record'),
        Icons.edit_note_rounded,
        () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RecordApplicationScreen()),
        ),
      ),
      (
        strings.t('dashboard.quick.schedule'),
        Icons.event_note_outlined,
        () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const ScheduleScreen())),
      ),
      (
        strings.t('dashboard.quick.product'),
        Icons.inventory_2_outlined,
        () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const FertiliserFormScreen())),
      ),
      (
        strings.t('dashboard.quick.reports'),
        Icons.insights_rounded,
        () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SeasonsScreen())),
      ),
    ];
    return Column(
      children: [
        for (var index = 0; index < actions.length; index += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: _QuickTile(
                    label: actions[index].$1,
                    icon: actions[index].$2,
                    prominent: index == 0,
                    onTap: actions[index].$3,
                  ),
                ),
                if (index + 1 < actions.length) ...[
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: _QuickTile(
                      label: actions[index + 1].$1,
                      icon: actions[index + 1].$2,
                      onTap: actions[index + 1].$3,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.prominent = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      color: prominent ? AppColors.forest : AppColors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.lg,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: prominent ? AppColors.lime : AppColors.forest,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: prominent ? AppColors.white : AppColors.charcoal,
              ),
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 13,
            color: prominent ? AppColors.lime : AppColors.tertiary,
          ),
        ],
      ),
    );
  }
}

class ApplicationScheduleItem extends StatelessWidget {
  const ApplicationScheduleItem({
    super.key,
    required this.entry,
    this.onRecord,
  });

  final ScheduleEntry entry;
  final VoidCallback? onRecord;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final weightUnit = context.watch<AppState>().settings.weightUnit;
    final completed = entry.status == ScheduleStatus.completed;
    final overdue = entry.overdue;
    final statusColor = completed
        ? AppColors.leaf
        : overdue
        ? AppColors.danger
        : AppColors.info;
    final statusBackground = completed
        ? AppColors.limeSoft
        : overdue
        ? AppColors.dangerSoft
        : AppColors.infoSoft;

    return AppCard(
      onTap: onRecord,
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            decoration: BoxDecoration(
              color: completed ? AppColors.limeSoft : AppColors.cream,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                Text(
                  '${entry.date.day}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.forest,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  Formatters.shortDate(entry.date).split(' ').last,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${entry.plotName} · ${entry.cropName}',
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StatusBadge(
                      label: completed
                          ? strings.t('schedule.tab.completed')
                          : overdue
                          ? strings.t('schedule.tab.overdue')
                          : strings.t('schedule.tab.upcoming'),
                      color: statusColor,
                      background: statusBackground,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${entry.productName} ${entry.productLabel} · ${Formatters.kilograms(entry.quantityKg, unit: weightUnit)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.stageName,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.leaf,
                  ),
                ),
                if (entry.datesEstimated) ...[
                  const SizedBox(height: 4),
                  Text(
                    strings.t('schedule.estimated'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CalculationTile extends StatelessWidget {
  const CalculationTile({super.key, required this.calculation, this.onDelete});

  final CalculationRecord calculation;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultsScreen(calculation: calculation, saved: true),
        ),
      ),
      child: Row(
        children: [
          IconSurface(
            icon: Icons.spa_rounded,
            color: AppColors.leaf,
            background: AppColors.limeSoft,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        calculation.cropName,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (calculation.isDemo) const DemoBadge(),
                  ],
                ),
                Text(
                  '${calculation.plotName} · ${calculation.areaLabel}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                Text(
                  Formatters.date(calculation.createdAt),
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: strings.t('common.delete'),
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: AppColors.tertiary,
              ),
            ),
          const SizedBox(width: AppSpace.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.costTotals(calculation.lines, calculation.currency),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.forest,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                '${calculation.totalBags} ${strings.t('results.bags').toLowerCase()}',
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
