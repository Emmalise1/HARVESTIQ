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

class SeasonsScreen extends StatelessWidget {
  const SeasonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final seasons = state.seasonHistory;

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('seasons.title'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SeasonFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: Text(strings.t('seasons.add')),
      ),
      body: SafeArea(
        bottom: false,
        child: seasons.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: EmptyState(
                  title: strings.t('seasons.empty.title'),
                  body: strings.t('seasons.empty.body'),
                  icon: Icons.spa_rounded,
                  actionLabel: strings.t('seasons.add'),
                  onAction: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SeasonFormScreen()),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, 96),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.t('seasons.chart.spending'),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpace.lg),
                        GroupedBarChart(
                          series: [
                            for (final season in seasons.reversed)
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
                            ChartLegendItem(label: strings.t('seasons.chart.planned'), color: AppColors.leaf),
                            ChartLegendItem(label: strings.t('seasons.chart.actual'), color: AppColors.terracotta),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.t('seasons.chart.yield'),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpace.lg),
                        Builder(
                          builder: (context) {
                            final ordered = seasons.reversed.toList();
                            final values = ordered
                                .map((season) => state.yieldPerHectare(season) ?? 0)
                                .toList();
                            return Sparkline(
                              values: values,
                              labels: ordered.map((season) => season.name).toList(),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpace.md),
                        Text(
                          strings.t('seasons.noYield'),
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  Callout(message: strings.t('seasons.note'), tone: CalloutTone.neutral),
                  const SizedBox(height: AppSpace.xl),
                  for (final season in seasons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: SeasonCard(season: season),
                    ),
                ],
              ),
      ),
    );
  }
}

class SeasonCard extends StatelessWidget {
  const SeasonCard({super.key, required this.season});

  final SeasonRecord season;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final yieldPerHa = state.yieldPerHectare(season);

    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SeasonFormScreen(seasonId: season.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconSurface(
                icon: Icons.agriculture_rounded,
                color: AppColors.terracotta,
                background: AppColors.terracottaSoft,
                size: 42,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(season.name, style: theme.textTheme.titleMedium)),
                        if (season.isDemo) const DemoBadge(),
                      ],
                    ),
                    Text(
                      '${season.plotName} · ${season.cropName}',
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          KeyValueRow(
            label: strings.t('seasons.quantity'),
            value: '${Formatters.number(season.harvestQuantity, decimals: 0)} ${season.yieldUnit}',
          ),
          if (yieldPerHa != null)
            KeyValueRow(
              label: strings.t('seasons.yieldPerHa'),
              value:
                  '${Formatters.number(yieldPerHa, decimals: 0)} ${state.yieldUnitLabel(season)}/ha',
              emphasised: true,
            )
          else
            KeyValueRow(label: strings.t('seasons.yieldPerHa'), value: strings.t('common.notSet')),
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
          if (season.harvestDate != null)
            KeyValueRow(
              label: strings.t('seasons.harvest'),
              value: Formatters.date(season.harvestDate!),
            ),
          if (season.observations.isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Text(season.observations, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary)),
          ],
        ],
      ),
    );
  }
}

class SeasonFormScreen extends StatefulWidget {
  const SeasonFormScreen({super.key, this.seasonId});

  final String? seasonId;

  @override
  State<SeasonFormScreen> createState() => _SeasonFormScreenState();
}

class _SeasonFormScreenState extends State<SeasonFormScreen> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _plannedController = TextEditingController();
  final _actualController = TextEditingController();
  final _observationsController = TextEditingController();

  String? _plotId;
  String? _cropId;
  DateTime? _plantingDate;
  DateTime? _harvestDate;
  String _yieldUnit = 'kg';
  String? _error;
  SeasonRecord? _existing;

  bool get isEditing => widget.seasonId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_existing != null || widget.seasonId == null) return;
    final matches = context
        .read<AppState>()
        .seasons
        .where((season) => season.id == widget.seasonId)
        .toList();
    if (matches.isEmpty) return;
    final existing = matches.first;
    _existing = existing;
    _nameController.text = existing.name;
    _quantityController.text = existing.harvestQuantity.toString();
    _plannedController.text = existing.plannedSpend?.toString() ?? '';
    _actualController.text = existing.actualSpend?.toString() ?? '';
    _observationsController.text = existing.observations;
    _plotId = existing.plotId;
    final cropMatches = context
        .read<AppState>()
        .crops
        .where((crop) => crop.name == existing.cropName)
        .toList();
    _cropId = cropMatches.isEmpty ? null : cropMatches.first.id;
    _plantingDate = existing.plantingDate;
    _harvestDate = existing.harvestDate;
    _yieldUnit = existing.yieldUnit;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _plannedController.dispose();
    _actualController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool planting}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: planting
          ? _plantingDate ?? DateTime.now()
          : _harvestDate ?? DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (planting) {
        _plantingDate = picked;
      } else {
        _harvestDate = picked;
      }
    });
  }

  Future<void> _pickPlot() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final selected = await showOptionSheet<String>(
      context: context,
      title: strings.t('seasons.plot'),
      children: [
        for (final plot in state.plots)
          OptionSheetTile(
            title: plot.name,
            subtitle: Formatters.area(plot.areaValue, plot.areaUnit),
            selected: plot.id == _plotId,
            onTap: () => Navigator.of(context).pop(plot.id),
          ),
      ],
    );
    if (selected != null) {
      final plot = state.plotById(selected);
      setState(() {
        _plotId = selected;
        if (plot?.cropId != null) _cropId = plot!.cropId;
      });
    }
  }

  Future<void> _pickCrop() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final selected = await showOptionSheet<String>(
      context: context,
      title: strings.t('seasons.crop'),
      children: [
        for (final crop in state.crops)
          OptionSheetTile(
            title: crop.name,
            selected: crop.id == _cropId,
            icon: crop.icon,
            onTap: () => Navigator.of(context).pop(crop.id),
          ),
      ],
    );
    if (selected != null) setState(() => _cropId = selected);
  }

  Future<void> _save() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final quantity = double.tryParse(_quantityController.text.replaceAll(',', '.'));
    if (_plotId == null || _nameController.text.trim().isEmpty || quantity == null) {
      setState(() => _error = strings.t('error.generic'));
      return;
    }
    final plot = state.plotById(_plotId);
    final cropName = state.cropById(_cropId)?.name ?? state.cropById(plot?.cropId)?.name ?? '';
    final planned = double.tryParse(_plannedController.text.replaceAll(',', '.'));
    final actual = double.tryParse(_actualController.text.replaceAll(',', '.'));

    if (isEditing && _existing != null) {
      await state.updateSeason(
        _existing!.copyWith(
          name: _nameController.text.trim(),
          harvestQuantity: quantity,
          yieldUnit: _yieldUnit,
          plannedSpend: planned,
          actualSpend: actual,
          observations: _observationsController.text.trim(),
          plantingDate: _plantingDate,
          harvestDate: _harvestDate,
        ),
      );
    } else {
      await state.addSeason(
        SeasonRecord(
          id: state.newId(),
          ownerId: state.user?.id ?? 'guest',
          name: _nameController.text.trim(),
          plotId: _plotId!,
          plotName: plot?.name ?? '',
          cropName: cropName,
          plantingDate: _plantingDate,
          harvestDate: _harvestDate,
          harvestQuantity: quantity,
          yieldUnit: _yieldUnit,
          plannedSpend: planned,
          actualSpend: actual,
          observations: _observationsController.text.trim(),
          isDemo: false,
          createdAt: DateTime.now(),
        ),
      );
    }
    if (!mounted) return;
    ToastNotification.show(context, strings.t('common.saved'));
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final strings = Strings.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: strings.t('seasons.delete.title'),
      body: strings.t('seasons.delete.body'),
      confirmLabel: strings.t('common.delete'),
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await context.read<AppState>().deleteSeason(widget.seasonId!);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final state = context.watch<AppState>();
    final crop = state.cropById(_cropId);
    final plot = state.plotById(_plotId);
    final yieldPerHa = plot != null && plot.areaHectares > 0
        ? (double.tryParse(_quantityController.text.replaceAll(',', '.')) ?? 0) /
            plot.areaHectares
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t(isEditing ? 'common.edit' : 'seasons.add')),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_error != null) ...[
                  Callout(message: _error!, tone: CalloutTone.danger),
                  const SizedBox(height: AppSpace.lg),
                ],
                LabeledField(
                  label: strings.t('seasons.name'),
                  requiredField: true,
                  child: TextFormField(
                    controller: _nameController,
                    style: AppInputs.text,
                    decoration: const InputDecoration(hintText: '2026 wet season'),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('seasons.plot'),
                  requiredField: true,
                  child: InkWell(
                    onTap: _pickPlot,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: InputDecorator(
                      decoration: const InputDecoration(suffixIcon: Icon(Icons.expand_more_rounded)),
                      child: Text(plot?.name ?? strings.t('common.select')),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('seasons.crop'),
                  child: InkWell(
                    onTap: _pickCrop,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: InputDecorator(
                      decoration: const InputDecoration(suffixIcon: Icon(Icons.expand_more_rounded)),
                      child: Text(crop?.name ?? strings.t('common.notSet')),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                Row(
                  children: [
                    Expanded(
                      child: _SeasonDateField(
                        label: strings.t('seasons.planting'),
                        value: _plantingDate,
                        onTap: () => _pickDate(planting: true),
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: _SeasonDateField(
                        label: strings.t('seasons.harvest'),
                        value: _harvestDate,
                        onTap: () => _pickDate(planting: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                NumberField(
                  label: strings.t('seasons.quantity'),
                  requiredField: true,
                  controller: _quantityController,
                  hint: '0',
                  suffix: _yieldUnit,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpace.md),
                Wrap(
                  spacing: AppSpace.sm,
                  children: [
                    for (final unit in ['kg', 'bags', 'crates'])
                      ChoiceChip(
                        label: Text(unit),
                        selected: _yieldUnit == unit,
                        onSelected: (_) => setState(() => _yieldUnit = unit),
                      ),
                  ],
                ),
                if (yieldPerHa != null) ...[
                  const SizedBox(height: AppSpace.md),
                  Callout(
                    tone: CalloutTone.neutral,
                    message: yieldPerHa > 0
                        ? '${strings.t('seasons.yieldPerHa')}: ${Formatters.number(yieldPerHa, decimals: 0)} $_yieldUnit/ha'
                        : strings.t('seasons.noYield'),
                  ),
                ],
                const SizedBox(height: AppSpace.lg),
                NumberField(
                  label: strings.t('seasons.plannedSpend'),
                  controller: _plannedController,
                  hint: '0',
                  suffix: UnitLabels.currencySymbol[state.settings.currency],
                ),
                const SizedBox(height: AppSpace.lg),
                NumberField(
                  label: strings.t('seasons.actualSpend'),
                  controller: _actualController,
                  hint: '0',
                  suffix: UnitLabels.currencySymbol[state.settings.currency],
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('seasons.observations'),
                  hint: strings.t('common.optional'),
                  child: TextFormField(
                    controller: _observationsController,
                    style: AppInputs.text,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                PrimaryButton(
                  label: strings.t('common.save'),
                  icon: Icons.check_rounded,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SeasonDateField extends StatelessWidget {
  const _SeasonDateField({required this.label, required this.value, required this.onTap});

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelSmall),
          Text(
            value == null ? Strings.of(context).t('common.notSet') : Formatters.date(value!),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
