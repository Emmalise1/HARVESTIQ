import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import 'calculator/calculator_screen.dart';
import 'dashboard_screen.dart';
import 'plot_form_screen.dart';
import 'record_application_screen.dart';
import 'seasons_screen.dart';

class PlotDetailScreen extends StatefulWidget {
  const PlotDetailScreen({super.key, required this.plotId});

  final String plotId;

  @override
  State<PlotDetailScreen> createState() => _PlotDetailScreenState();
}

class _PlotDetailScreenState extends State<PlotDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(length: 4, vsync: this);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final state = context.watch<AppState>();
    final plot = state.plotById(widget.plotId);
    if (plot == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: EmptyState(
            title: strings.t('plots.empty.title'),
            body: strings.t('plots.empty.body'),
          ),
        ),
      );
    }

    final crop = state.cropById(plot.cropId);
    final plans = state.calculationsForPlot(plot.id);
    final applications = state.applicationsForPlot(plot.id);
    final seasons = state.seasonsForPlot(plot.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(plot.name),
        actions: [
          IconButton(
            tooltip: strings.t('common.edit'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PlotFormScreen(plotId: plot.id)),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _controller,
          isScrollable: true,
          tabs: [
            Tab(text: strings.t('common.details')),
            Tab(text: strings.t('plot.detail.plans')),
            Tab(text: strings.t('plot.detail.applications')),
            Tab(text: strings.t('plot.detail.seasons')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _controller,
        children: [
          _OverviewTab(plot: plot, crop: crop),
          _PlansTab(plot: plot, plans: plans),
          _ApplicationsTab(plot: plot, applications: applications),
          _SeasonsTab(plot: plot, seasons: seasons),
        ],
      ),
      floatingActionButton: _controller.index == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CalculatorScreen(preselectedPlotId: plot.id),
                ),
              ),
              icon: const Icon(Icons.calculate_outlined),
              label: Text(strings.t('plot.detail.calculate')),
            )
          : null,
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.plot, required this.crop});

  final Plot plot;
  final Crop? crop;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
      children: [
        CoverImage(
          asset: plot.photoAsset,
          height: 180,
          fallbackIcon: crop?.icon ?? Icons.spa_rounded,
        ),
        const SizedBox(height: AppSpace.lg),
        Row(
          children: [
            Expanded(
              child: Text(plot.name, style: theme.textTheme.headlineSmall),
            ),
            if (plot.isDemo) const DemoBadge(),
            if (plot.archived)
              StatusBadge(
                label: strings.t('plots.archived'),
                color: AppColors.secondary,
                background: AppColors.cream,
                icon: Icons.archive_rounded,
              ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        AppCard(
          child: Column(
            children: [
              KeyValueRow(label: strings.t('plots.area'), value: Formatters.area(plot.areaValue, plot.areaUnit)),
              KeyValueRow(label: strings.t('plots.converted'), value: Formatters.hectares(plot.areaHectares)),
              KeyValueRow(label: strings.t('plots.crop'), value: crop?.name ?? strings.t('plots.noCrop')),
              KeyValueRow(label: strings.t('plots.soil'), value: UnitLabels.soil[plot.soilType] ?? ''),
              KeyValueRow(
                label: strings.t('plots.planting'),
                value: plot.plantingDate == null ? strings.t('common.notSet') : Formatters.date(plot.plantingDate!),
              ),
              KeyValueRow(
                label: strings.t('plots.harvest'),
                value: plot.expectedHarvestDate == null
                    ? strings.t('common.notSet')
                    : Formatters.date(plot.expectedHarvestDate!),
              ),
              if (plot.location.isNotEmpty) KeyValueRow(label: strings.t('plots.location'), value: plot.location),
            ],
          ),
        ),
        if (crop != null) ...[
          const SizedBox(height: AppSpace.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(strings.t('calc.target.title'), style: theme.textTheme.titleMedium)),
                    if (crop!.provenance == Provenance.demonstration) const DemoBadge(),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                KeyValueRow(label: strings.t('calc.target.n'), value: '${crop!.target.n} kg/ha'),
                KeyValueRow(label: strings.t('calc.target.p'), value: '${crop!.target.p2o5} kg/ha'),
                KeyValueRow(label: strings.t('calc.target.k'), value: '${crop!.target.k2o} kg/ha'),
                const SizedBox(height: AppSpace.sm),
                Text(strings.tf('calc.target.source', {'source': crop!.source}),
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary)),
              ],
            ),
          ),
        ],
        if (plot.notes.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.t('plots.notes'), style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpace.xs),
                Text(plot.notes, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.secondary)),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpace.xxl),
      ],
    );
  }
}

class _PlansTab extends StatelessWidget {
  const _PlansTab({required this.plot, required this.plans});

  final Plot plot;
  final List<CalculationRecord> plans;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    if (plans.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: EmptyState(
          title: strings.t('plot.detail.plans.empty.title'),
          body: strings.t('plot.detail.plans.empty.body'),
          icon: Icons.assignment_outlined,
          actionLabel: strings.t('plot.detail.calculate'),
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CalculatorScreen(preselectedPlotId: plot.id)),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
      children: [
        for (final plan in plans)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: CalculationTile(calculation: plan),
          ),
      ],
    );
  }
}

class _ApplicationsTab extends StatelessWidget {
  const _ApplicationsTab({required this.plot, required this.applications});

  final Plot plot;
  final List<ApplicationRecord> applications;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final weightUnit = context.watch<AppState>().settings.weightUnit;
    if (applications.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: EmptyState(
          title: strings.t('plot.detail.applications.empty.title'),
          body: strings.t('plot.detail.applications.empty.body'),
          icon: Icons.edit_note_rounded,
          actionLabel: strings.t('record.title'),
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => RecordApplicationScreen(preselectedPlotId: plot.id)),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
      children: [
        for (final record in applications)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconSurface(
                        icon: Icons.grass_rounded,
                        color: AppColors.leaf,
                        background: AppColors.limeSoft,
                        size: 38,
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${record.productName} ${record.productLabel}',
                                style: theme.textTheme.titleSmall),
                            Text(
                              '${record.stageName} · ${Formatters.date(record.date)}',
                              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ),
                      if (record.isDemo) const DemoBadge(),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  KeyValueRow(
                    label: strings.t('record.planned'),
                    value: Formatters.kilograms(record.plannedKg, unit: weightUnit),
                  ),
                  KeyValueRow(
                    label: strings.t('record.actual'),
                    value: Formatters.kilograms(record.actualKg, unit: weightUnit),
                  ),
                  KeyValueRow(
                    label: strings.t('record.compare.difference'),
                    value:
                        '${record.differenceKg >= 0 ? '+' : ''}${Formatters.kilograms(record.differenceKg, unit: weightUnit)}',
                  ),
                  if (record.notes.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(record.notes, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SeasonsTab extends StatelessWidget {
  const _SeasonsTab({required this.plot, required this.seasons});

  final Plot plot;
  final List<SeasonRecord> seasons;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    if (seasons.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: EmptyState(
          title: strings.t('plot.detail.seasons.empty.title'),
          body: strings.t('plot.detail.seasons.empty.body'),
          icon: Icons.spa_rounded,
          actionLabel: strings.t('seasons.add'),
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SeasonsScreen()),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
      children: [
        for (final season in seasons)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(season.name, style: theme.textTheme.titleMedium)),
                      if (season.isDemo) const DemoBadge(),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  if (season.harvestQuantity > 0)
                    KeyValueRow(
                      label: strings.t('seasons.quantity'),
                      value: '${Formatters.number(season.harvestQuantity, decimals: 0)} ${season.yieldUnit}',
                    ),
                  if (state.yieldPerHectare(season) != null)
                    KeyValueRow(
                      label: strings.t('seasons.yieldPerHa'),
                      value:
                          '${Formatters.number(state.yieldPerHectare(season)!, decimals: 0)} ${state.yieldUnitLabel(season)}/ha',
                      emphasised: true,
                    ),
                  if (season.plannedSpend != null)
                    KeyValueRow(
                      label: strings.t('seasons.plannedSpend'),
                      value: Formatters.currency(season.plannedSpend!, state.settings.currency),
                    ),
                  if (season.actualSpend != null)
                    KeyValueRow(
                      label: strings.t('seasons.actualSpend'),
                      value: Formatters.currency(season.actualSpend!, state.settings.currency),
                    ),
                  if (season.observations.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(season.observations,
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
