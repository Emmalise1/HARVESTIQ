import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/charts.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../engine/calculation_engine.dart';
import '../engine/explanation_engine.dart';
import '../models/models.dart';
import 'record_application_screen.dart';
import 'report_screen.dart';
import 'schedule_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.calculation,
    required this.saved,
  });

  final CalculationRecord calculation;
  final bool saved;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  CalculationRecord? _record;
  List<CalculationResult> _variants = const [];
  bool _compared = false;
  bool _expandedExplanation = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _record = widget.calculation;
    _saved = widget.saved;
  }

  CalculationRecord get _current => _record!;

  void _computeVariants(AppState state) {
    if (_compared) return;
    _compared = true;
    final candidates = <String, FertiliserProduct>{
      for (final line in _current.lines)
        line.productId: FertiliserProduct(
          id: line.productId,
          name: line.name,
          type: line.type,
          nPercent: line.nPercent,
          p2o5Percent: line.p2o5Percent,
          k2oPercent: line.k2oPercent,
          bagSizeKg: line.bagSizeKg,
          pricePerBag: line.pricePerBag,
          currency: line.currency,
          supplier: line.supplier,
          availability: Availability.available,
          pricing: line.pricing,
          selected: true,
          disabled: false,
          updatedAt: _current.createdAt,
        ),
      for (final product in state.products)
        if (!product.disabled && product.compositionValid) product.id: product,
    };
    final products = candidates.values.toList();
    final variants = CalculationEngine.solveVariants(
      input: CalculationInput(
        areaHectares: _current.areaHectares,
        targetsPerHectare: _current.targets,
        products: products,
      ),
    );
    setState(() {
      _variants = variants;
    });
  }

  void _useVariant(AppState state, CalculationResult variant) {
    final becomesNewPlan = _saved;
    final balances = variant.balances;
    final explanation = ExplanationEngine.paragraphs(
      plotName: _current.plotName,
      areaHectares: _current.areaHectares,
      cropName: _current.cropName,
      targetsPerHectare: _current.targets,
      result: variant,
      currency: _current.currency,
    ).join('\n\n');
    setState(() {
      _saved = false;
      _record = CalculationRecord(
        id: becomesNewPlan ? state.newId() : _current.id,
        ownerId: _current.ownerId,
        plotId: _current.plotId,
        plotName: _current.plotName,
        areaHectares: _current.areaHectares,
        areaLabel: _current.areaLabel,
        soilType: _current.soilType,
        cropId: _current.cropId,
        cropName: _current.cropName,
        targets: _current.targets,
        lines: variant.lines,
        balances: balances,
        totalCost: variant.totalCost,
        totalBags: variant.totalBags,
        totalRequiredKg: variant.totalRequiredKg,
        totalPurchasedKg: variant.totalPurchasedKg,
        currency: variant.hasMixedCurrencies
            ? _current.currency
            : variant.dominantCurrency,
        method: CalculationEngine.methodDescription.join(' '),
        explanation: explanation,
        warnings: variant.warnings,
        sourceLabel: _current.sourceLabel,
        provenance: _current.provenance,
        createdAt: _current.createdAt,
        isDemo: _current.isDemo,
        plantingDate: _current.plantingDate,
        notes: _current.notes,
      );
    });
    ToastNotification.show(context, strings(context).t('results.compare.use'));
  }

  Future<void> _save(AppState state) async {
    final strings = Strings.of(context);
    final existing = state.calculationById(_current.id);
    if (existing == null) {
      await state.saveCalculation(_current);
    }
    if (!mounted) return;
    setState(() => _saved = true);
    ToastNotification.show(context, strings.t('results.saved.title'));
  }

  Future<void> _share() async {
    final strings = Strings.of(context);
    final buffer = StringBuffer()
      ..writeln('HARVESTIQ - ${strings.t('results.title')}')
      ..writeln(
        '${_current.cropName} · ${_current.plotName} · ${_current.areaLabel}',
      )
      ..writeln()
      ..writeln(strings.t('results.targets'));
    for (final balance in _current.balances) {
      buffer.writeln(
        '${UnitLabels.nutrientLong[balance.kind]}: ${balance.targetKg.toStringAsFixed(1)} kg target, '
        '${balance.suppliedKg.toStringAsFixed(1)} kg planned supply',
      );
    }
    buffer
      ..writeln()
      ..writeln(strings.t('results.products'));
    for (final line in _current.lines) {
      buffer.writeln(
        '${line.name} ${line.label}: ${line.quantityRequiredKg.toStringAsFixed(2)} kg, '
        '${line.bagsToBuy} bag(s), ${Formatters.currency(line.cost, line.currency)}',
      );
    }
    buffer
      ..writeln()
      ..writeln(
        '${strings.t('results.total')}: ${Formatters.costTotals(_current.lines, _current.currency)}',
      )
      ..writeln()
      ..writeln(_current.explanation);
    await SharePlus.instance.share(
      ShareParams(
        text: buffer.toString(),
        subject: 'HARVESTIQ ${_current.cropName} plan',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final record = _current;
    final currency = record.currency;

    if (!_compared) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _computeVariants(state);
      });
    }

    final areaUnit = UnitLabels.areaLong[state.settings.areaUnit] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t('results.title')),
        actions: [
          IconButton(
            tooltip: strings.t('results.actions.share'),
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: _share,
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: record.lines.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: EmptyState(
                  title: strings.t('results.empty.title'),
                  body: strings.t('results.empty.body'),
                  icon: Icons.calculate_rounded,
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.xxl,
                ),
                children: [
                  _SummaryCard(
                    record: record,
                    strings: strings,
                    weightUnit: state.settings.weightUnit,
                  ),
                  const SizedBox(height: AppSpace.lg),
                  SectionHeader(title: strings.t('results.coverage.title')),
                  AppCard(
                    child: NutrientCoverageChart(
                      rows: [
                        for (final balance in record.balances)
                          CoverageRowData(
                            label: UnitLabels.nutrientLong[balance.kind] ?? '',
                            target: balance.targetKg,
                            supplied: balance.suppliedKg,
                            targetLabel:
                                '${Formatters.number(balance.targetKg)} kg',
                            suppliedLabel:
                                '${Formatters.number(balance.suppliedKg)} kg',
                            deficitLabel: strings.tf('results.coverage.short', {
                              'value': Formatters.number(balance.deficitKg),
                            }),
                            overLabel: strings.tf('results.coverage.over', {
                              'value': Formatters.number(balance.oversupplyKg),
                            }),
                            coveredLabel: strings.t('results.coverage.covered'),
                            deficit: balance.deficitKg > 1e-6,
                            oversupply: balance.hasOversupply,
                            scaleMax:
                                (balance.targetKg > balance.suppliedKg
                                    ? balance.targetKg
                                    : balance.suppliedKg) *
                                1.08,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  SectionHeader(title: strings.t('results.products')),
                  for (final line in record.lines) ...[
                    ProductBreakdownCard(
                      line: line,
                      strings: strings,
                      weightUnit: state.settings.weightUnit,
                    ),
                    const SizedBox(height: AppSpace.md),
                  ],
                  if (record.warnings.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.sm),
                    AppCard(
                      color: AppColors.warningSoft,
                      borderColor: Colors.transparent,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.t('results.warnings.title'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.warning,
                            ),
                          ),
                          const SizedBox(height: AppSpace.sm),
                          for (final warning in record.warnings)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpace.xs,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.warning_amber_rounded,
                                    size: 16,
                                    color: AppColors.warning,
                                  ),
                                  const SizedBox(width: AppSpace.sm),
                                  Expanded(
                                    child: Text(
                                      warning,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpace.xl),
                  SectionHeader(title: strings.t('results.explanation.title')),
                  AppCard(
                    onTap: () => setState(
                      () => _expandedExplanation = !_expandedExplanation,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.help_outline_rounded,
                              color: AppColors.leaf,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpace.sm),
                            Expanded(
                              child: Text(
                                strings.t('results.explanation.body'),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Icon(
                              _expandedExplanation
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: AppColors.secondary,
                            ),
                          ],
                        ),
                        if (_expandedExplanation) ...[
                          const SizedBox(height: AppSpace.md),
                          const Divider(),
                          const SizedBox(height: AppSpace.md),
                          for (final paragraph in record.explanation.split(
                            '\n\n',
                          ))
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpace.md,
                              ),
                              child: Text(
                                paragraph,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.6,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  if (_variants.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.xl),
                    SectionHeader(
                      title: strings.t('results.compare.title'),
                      subtitle: strings.t('results.compare.hint'),
                    ),
                    for (final variant in _variants)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: _VariantCard(
                          variant: variant,
                          currentLines: record.lines,
                          areaHectares: record.areaHectares,
                          currency: currency,
                          strings: strings,
                          onUse: () => _useVariant(state, variant),
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpace.xl),
                  SectionHeader(title: strings.t('results.actions.save')),
                  _ActionsPanel(
                    strings: strings,
                    saved: _saved,
                    onSave: () => _save(state),
                    onSchedule: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ScheduleScreen()),
                    ),
                    onRecord: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RecordApplicationScreen(
                          calculation: record,
                          preselectedPlotId: record.plotId,
                        ),
                      ),
                    ),
                    onReport: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ReportScreen(calculation: record),
                      ),
                    ),
                    onEdit: () => Navigator.of(context).pop(),
                    onShare: _share,
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Text(
                    '${strings.t('settings.area')}: $areaUnit',
                    style: theme.textTheme.labelSmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }
}

Strings strings(BuildContext context) => Strings.of(context);

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.record,
    required this.strings,
    required this.weightUnit,
  });

  final CalculationRecord record;
  final Strings strings;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalNutrients = record.balances.fold<double>(
      0,
      (sum, balance) => sum + balance.targetKg,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.midnight, AppColors.forest],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: record.provenance == Provenance.verified
                    ? UnitLabels.provenance[Provenance.verified]!
                    : UnitLabels.provenance[Provenance.demonstration]!,
                color: AppColors.lime,
                background: AppColors.white.withValues(alpha: 0.14),
              ),
              const Spacer(),
              if (record.isDemo) const DemoBadge(),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            record.cropName,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.white,
            ),
          ),
          Text(
            '${record.plotName} · ${record.areaLabel}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.white.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: strings.t('results.total'),
                  value: Formatters.costTotals(record.lines, record.currency),
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: strings.t('results.bags'),
                  value: '${record.totalBags}',
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: strings.t('results.quantity'),
                  value: Formatters.kilograms(
                    record.totalRequiredKg,
                    unit: weightUnit,
                    decimals: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          const Divider(color: Colors.white24),
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final balance in record.balances)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.sm,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    '${UnitLabels.nutrient[balance.kind]} ${balance.targetKg.toStringAsFixed(0)} kg → ${balance.suppliedKg.toStringAsFixed(0)} kg',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
            ],
          ),
          if (totalNutrients == 0) const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.white.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.lime,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class ProductBreakdownCard extends StatelessWidget {
  const ProductBreakdownCard({
    super.key,
    required this.line,
    required this.strings,
    required this.weightUnit,
  });

  final ProductLine line;
  final Strings strings;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nutrients = <String>[];
    if (line.nutrientsSupplied[NutrientKind.nitrogen]! > 0) {
      nutrients.add(
        'N ${Formatters.kilograms(line.nutrientsSupplied[NutrientKind.nitrogen]!, unit: weightUnit)}',
      );
    }
    if (line.nutrientsSupplied[NutrientKind.phosphate]! > 0) {
      nutrients.add(
        'P2O5 ${Formatters.kilograms(line.nutrientsSupplied[NutrientKind.phosphate]!, unit: weightUnit)}',
      );
    }
    if (line.nutrientsSupplied[NutrientKind.potash]! > 0) {
      nutrients.add(
        'K2O ${Formatters.kilograms(line.nutrientsSupplied[NutrientKind.potash]!, unit: weightUnit)}',
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconSurface(
                icon: Icons.grain_rounded,
                color: AppColors.forest,
                background: AppColors.sage,
                size: 42,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.name, style: theme.textTheme.titleMedium),
                    Text(
                      '${line.label} · ${line.type}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${line.bagsToBuy} × ${line.bagSizeKg.toStringAsFixed(0)} kg',
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    line.hasPrice
                        ? Formatters.currency(line.cost, line.currency)
                        : strings.t('library.product.noPrice'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.leaf,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          const Divider(),
          const SizedBox(height: AppSpace.sm),
          KeyValueRow(
            label: strings.t('results.quantity'),
            value: Formatters.kilograms(
              line.quantityRequiredKg,
              unit: weightUnit,
            ),
            emphasised: true,
          ),
          KeyValueRow(
            label: strings.t('results.purchased'),
            value: Formatters.kilograms(
              line.quantityPurchasedKg,
              unit: weightUnit,
            ),
          ),
          KeyValueRow(
            label: strings.t('results.excess'),
            value: Formatters.kilograms(line.unusedKg, unit: weightUnit),
          ),
          if (line.hasPrice)
            KeyValueRow(
              label: strings.t('library.product.perKg'),
              value: Formatters.currency(line.pricePerKg, line.currency),
            ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final nutrient in nutrients)
                StatusBadge(
                  label: nutrient,
                  color: AppColors.forest,
                  background: AppColors.sage,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({
    required this.variant,
    required this.currentLines,
    required this.areaHectares,
    required this.currency,
    required this.strings,
    required this.onUse,
  });

  final CalculationResult variant;
  final List<ProductLine> currentLines;
  final double areaHectares;
  final Currency currency;
  final Strings strings;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final key = (variant.lines.map((line) => line.productId).toList()..sort())
        .join('|');
    final currentKey =
        (currentLines.map((line) => line.productId).toList()..sort()).join('|');
    final isCurrent = key == currentKey;
    final meetsTargets = variant.balances.every((balance) => balance.isCovered);
    final missingPrice = variant.lines.any((line) => !line.hasPrice);

    return AppCard(
      borderColor: isCurrent ? AppColors.leaf : AppColors.divider,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  variant.lines.map((line) => line.name).join(' + '),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (isCurrent)
                StatusBadge(
                  label: strings.t('results.compare.current'),
                  color: AppColors.leaf,
                )
              else if (meetsTargets)
                StatusBadge(
                  label: strings.t('results.coverage.covered'),
                  color: AppColors.leaf,
                  background: AppColors.limeSoft,
                  icon: Icons.check_rounded,
                )
              else
                StatusBadge(
                  label: strings.t('results.warnings.title'),
                  color: AppColors.danger,
                  background: AppColors.dangerSoft,
                  icon: Icons.warning_amber_rounded,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          KeyValueRow(
            label: strings.t('results.total'),
            value: variant.hasMixedCurrencies
                ? strings.t('results.currency.mixed')
                : Formatters.currency(variant.totalCost, currency),
            emphasised: true,
          ),
          KeyValueRow(
            label: strings.t('results.perHectare'),
            value: variant.hasMixedCurrencies || areaHectares <= 0
                ? strings.t('common.none')
                : Formatters.currency(
                    variant.totalCost / areaHectares,
                    currency,
                  ),
          ),
          KeyValueRow(
            label: strings.t('results.bags'),
            value: '${variant.totalBags}',
          ),
          if (missingPrice)
            Text(
              strings.t('results.price.missing'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.warning,
              ),
            ),
          if (!isCurrent) ...[
            const SizedBox(height: AppSpace.sm),
            SecondaryButton(
              label: strings.t('results.compare.use'),
              onPressed: onUse,
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionsPanel extends StatelessWidget {
  const _ActionsPanel({
    required this.strings,
    required this.saved,
    required this.onSave,
    required this.onSchedule,
    required this.onRecord,
    required this.onReport,
    required this.onEdit,
    required this.onShare,
  });

  final Strings strings;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onSchedule;
  final VoidCallback onRecord;
  final VoidCallback onReport;
  final VoidCallback onEdit;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PrimaryButton(
          label: saved
              ? strings.t('results.actions.schedule')
              : strings.t('results.actions.save'),
          icon: saved ? Icons.event_note_rounded : Icons.save_rounded,
          onPressed: saved ? onSchedule : onSave,
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: strings.t('results.actions.record'),
                icon: Icons.edit_note_rounded,
                onPressed: onRecord,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: SecondaryButton(
                label: strings.t('results.actions.pdf'),
                icon: Icons.picture_as_pdf_outlined,
                onPressed: onReport,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: strings.t('results.actions.share'),
                icon: Icons.ios_share_rounded,
                onPressed: onShare,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: SecondaryButton(
                label: strings.t('results.actions.edit'),
                icon: Icons.tune_rounded,
                onPressed: onEdit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
