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
import 'plot_detail_screen.dart';
import 'plot_form_screen.dart';

class PlotsScreen extends StatefulWidget {
  const PlotsScreen({super.key});

  @override
  State<PlotsScreen> createState() => _PlotsScreenState();
}

class _PlotsScreenState extends State<PlotsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _status = 'all';
  String _sort = 'updated';

  static const _statuses = ['all', 'active', 'archived'];
  static const _sorts = ['updated', 'name', 'area'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Plot> _filtered(AppState state, Strings strings) {
    final all = switch (_status) {
      'active' => state.plots.where((plot) => !plot.archived).toList(),
      'archived' => state.plots.where((plot) => plot.archived).toList(),
      _ => state.plots.toList(),
    };
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? all
        : all.where((plot) {
            final crop = state.cropById(plot.cropId)?.name ?? '';
            return plot.name.toLowerCase().contains(query) ||
                plot.location.toLowerCase().contains(query) ||
                crop.toLowerCase().contains(query);
          }).toList();
    filtered.sort((a, b) {
      switch (_sort) {
        case 'name':
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case 'area':
          return b.areaHectares.compareTo(a.areaHectares);
        default:
          return b.updatedAt.compareTo(a.updatedAt);
      }
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final plots = _filtered(state, strings);
    final archived = _status == 'archived';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(strings.t('plots.title'), style: theme.textTheme.headlineMedium),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.forest,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PlotFormScreen()),
                    ),
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(strings.t('plots.add')),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              child: SearchField(
                controller: _searchController,
                hint: strings.t('plots.search'),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              child: Row(
                children: [
                  Expanded(
                    child: FilterChips<String>(
                      options: _statuses,
                      selected: _status,
                      labelOf: (value) => strings.t('plots.filter.$value'),
                      onSelected: (value) => setState(() => _status = value),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sort_rounded, size: 21),
                    onSelected: (value) => setState(() => _sort = value),
                    itemBuilder: (context) => [
                      for (final option in _sorts)
                        PopupMenuItem(
                          value: option,
                          child: Row(
                            children: [
                              if (_sort == option)
                                const Icon(Icons.check_rounded, size: 18, color: AppColors.leaf)
                              else
                                const SizedBox(width: 18),
                              const SizedBox(width: AppSpace.sm),
                              Text(strings.t('plots.sort.$option')),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Expanded(
              child: plots.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      child: archived
                          ? EmptyState(
                              title: strings.t('plots.archived.empty.title'),
                              body: strings.t('plots.archived.empty.body'),
                              icon: Icons.inventory_2_outlined,
                            )
                          : EmptyState(
                              title: strings.t('plots.empty.title'),
                              body: strings.t('plots.empty.body'),
                              icon: Icons.grid_view_rounded,
                              actionLabel: strings.t('plots.add'),
                              onAction: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const PlotFormScreen()),
                              ),
                            ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.xxl),
                      itemCount: plots.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: PlotCard(plot: plots[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlotCard extends StatelessWidget {
  const PlotCard({super.key, required this.plot});

  final Plot plot;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final crop = state.cropById(plot.cropId);

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PlotDetailScreen(plotId: plot.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoverImage(
            asset: plot.photoAsset,
            height: 130,
            borderRadius: AppRadius.lg,
            fallbackIcon: crop?.icon ?? Icons.spa_rounded,
            fallbackGradient: const [AppColors.forest, AppColors.leaf],
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(plot.name, style: theme.textTheme.titleMedium),
                    ),
                    if (plot.archived)
                      StatusBadge(
                        label: strings.t('plots.archived'),
                        color: AppColors.secondary,
                        background: AppColors.cream,
                        icon: Icons.archive_rounded,
                      )
                    else if (plot.isDemo)
                      const DemoBadge(),
                  ],
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  crop?.name ?? strings.t('plots.noCrop'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.leaf),
                ),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.xs,
                  children: [
                    _MetaPill(
                      icon: Icons.straighten_rounded,
                      label: Formatters.area(plot.areaValue, plot.areaUnit),
                    ),
                    _MetaPill(
                      icon: Icons.landscape_rounded,
                      label: UnitLabels.soil[plot.soilType] ?? '',
                    ),
                    if (plot.location.isNotEmpty)
                      _MetaPill(icon: Icons.place_outlined, label: plot.location),
                  ],
                ),
                if (plot.plantingDate != null) ...[
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    '${strings.t('plots.planting')}: ${Formatters.date(plot.plantingDate!)}',
                    style: theme.textTheme.labelSmall,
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.secondary),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: AppColors.charcoal)),
        ],
      ),
    );
  }
}
