import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/app_state.dart';
import '../../engine/units.dart';
import '../../models/models.dart';
import '../results_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, this.preselectedPlotId});

  final String? preselectedPlotId;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  int _step = 0;
  Plot? _plot;
  AreaUnit _areaUnit = AreaUnit.hectares;
  SoilType _soilType = SoilType.loamy;
  String _cropId = '';
  late NutrientTarget _targets;
  final Set<String> _selectedProductIds = {};
  final _notesController = TextEditingController();
  final _areaController = TextEditingController();
  final _soilTestController = TextEditingController();
  final _cropSearchController = TextEditingController();
  String _cropQuery = '';
  String? _stepError;
  bool _calculating = false;

  static const _stepKeys = [
    'calc.step.plot',
    'calc.step.soil',
    'calc.step.nutrients',
    'calc.step.products',
    'calc.step.review',
  ];

  @override
  void initState() {
    super.initState();
    _targets = const NutrientTarget(n: 0, p2o5: 0, k2o: 0);
    final state = context.read<AppState>();
    _areaUnit = state.settings.areaUnit;
    final preselected = state.plotById(widget.preselectedPlotId);
    if (preselected != null) {
      _plot = preselected;
      _areaUnit = preselected.areaUnit;
      _soilType = preselected.soilType;
      _cropId = preselected.cropId ?? '';
      _loadCropTargets();
    }
    for (final product in state.products) {
      if (!product.disabled && product.selected) _selectedProductIds.add(product.id);
    }
    _syncPlotFields();
  }

  void _loadCropTargets() {
    final crop = context.read<AppState>().cropById(_cropId);
    if (crop != null) _targets = crop.target;
  }

  void _syncPlotFields() {
    if (_plot != null) {
      _areaController.text = _plot!.areaValue.toString();
      _areaUnit = _plot!.areaUnit;
      _soilType = _plot!.soilType;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _areaController.dispose();
    _soilTestController.dispose();
    _cropSearchController.dispose();
    super.dispose();
  }

  double get _areaHectares {
    if (_plot != null) return _plot!.areaHectares;
    final value = double.tryParse(_areaController.text.replaceAll(',', '.'));
    if (value == null) return 0;
    return areaToHectares(value, _areaUnit);
  }

  String get _areaLabel {
    if (_areaController.text.isEmpty) return '';
    final value = double.tryParse(_areaController.text.replaceAll(',', '.')) ?? 0;
    return Formatters.area(value, _areaUnit);
  }

  double get _soilTestCredit {
    final value = double.tryParse(_soilTestController.text.replaceAll(',', '.'));
    if (value == null || !value.isFinite || value <= 0) return 0;
    return value;
  }

  NutrientTarget get _effectiveTargets {
    final credit = _soilTestCredit;
    if (credit <= 0) return _targets;
    return _targets.copyWith(n: max(0, _targets.n - credit));
  }

  bool get _targetsAreEmpty =>
      _effectiveTargets.n <= 0 &&
      _effectiveTargets.p2o5 <= 0 &&
      _effectiveTargets.k2o <= 0;

  bool _validateStep(Strings strings) {
    switch (_step) {
      case 0:
        if (_cropId.isEmpty) return _setError(strings.t('calc.error.crop'));
        if (_plot == null && _areaHectares <= 0) {
          return _setError(strings.t('calc.error.area'));
        }
        return _setOk();
      case 1:
        if (_plot == null) {
          final value = double.tryParse(_areaController.text.replaceAll(',', '.'));
          if (value == null) return _setError(strings.t('calc.error.area'));
          final error = validateAreaValue(value, _areaUnit);
          if (error != null) return _setError(error);
        }
        final soilTestText = _soilTestController.text.trim();
        if (soilTestText.isNotEmpty) {
          final soilTest = double.tryParse(soilTestText.replaceAll(',', '.'));
          if (soilTest == null || !soilTest.isFinite || soilTest < 0) {
            return _setError(strings.t('calc.soil.test.invalid'));
          }
        }
        return _setOk();
      case 3:
        if (_selectedProductIds.isEmpty) return _setError(strings.t('calc.error.noProducts'));
        return _setOk();
      default:
        return _setOk();
    }
  }

  bool _setError(String message) {
    setState(() => _stepError = message);
    return false;
  }

  bool _setOk() {
    if (_stepError != null) setState(() => _stepError = null);
    return true;
  }

  void _next() {
    final strings = Strings.of(context);
    if (!_validateStep(strings)) return;
    if (_step == _stepKeys.length - 1) {
      _calculate();
      return;
    }
    setState(() => _step += 1);
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _step -= 1;
      _stepError = null;
    });
  }

  Future<void> _calculate() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final crop = state.cropById(_cropId);
    if (crop == null) {
      _setError(strings.t('calc.error.crop'));
      return;
    }
    if (_targetsAreEmpty) {
      _setError(strings.t('calc.error.noTargets'));
      return;
    }
    final products = state.products
        .where((product) => _selectedProductIds.contains(product.id))
        .toList();
    setState(() => _calculating = true);
    final record = state.buildCalculation(
      plotId: _plot?.id,
      plotName: _plot?.name ?? strings.t('calc.plot.unsavedName'),
      areaHectares: _areaHectares,
      areaLabel: _areaLabel,
      soilType: _soilType,
      crop: crop.copyWith(target: _effectiveTargets),
      products: products,
      plantingDate: _plot?.plantingDate,
      notes: _notesController.text.trim(),
      currency: state.settings.currency,
      nitrogenCreditKgPerHa: _soilTestCredit,
    );
    if (!mounted) return;
    setState(() => _calculating = false);
    if (record.lines.isEmpty) {
      _setError(record.warnings.isEmpty ? strings.t('calc.error.noCoverage') : record.warnings.first);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(calculation: record, saved: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t('calc.title')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _back,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.sm, AppSpace.lg, AppSpace.lg),
              child: StepperProgress(
                currentIndex: _step,
                labels: [for (final key in _stepKeys) strings.t(key)],
                onStepTap: (index) {
                  if (index < _step) setState(() => _step = index);
                },
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.xxl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_stepError != null) ...[
                        Callout(message: _stepError!, tone: CalloutTone.danger),
                        const SizedBox(height: AppSpace.lg),
                      ],
                      ..._stepContent(strings, state, theme),
                    ],
                  ),
                ),
              ),
            ),
            _footer(strings),
          ],
        ),
      ),
    );
  }

  List<Widget> _stepContent(Strings strings, AppState state, ThemeData theme) {
    switch (_step) {
      case 0:
        return _plotStep(strings, state, theme);
      case 1:
        return _soilStep(strings, state, theme);
      case 2:
        return _nutrientStep(strings, state, theme);
      case 3:
        return _productStep(strings, state, theme);
      default:
        return _reviewStep(strings, state, theme);
    }
  }

  List<Widget> _plotStep(Strings strings, AppState state, ThemeData theme) {
    final crops = state.crops.where((crop) {
      final query = _cropQuery.trim().toLowerCase();
      return query.isEmpty || crop.name.toLowerCase().contains(query);
    }).toList();

    return [
      Text(strings.t('calc.plot.existing'), style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpace.md),
      if (state.activePlots.isEmpty)
        Callout(message: strings.t('plots.empty.body'), tone: CalloutTone.neutral)
      else
        Wrap(
          spacing: AppSpace.md,
          runSpacing: AppSpace.md,
          children: [
            for (final plot in state.activePlots)
              ChoiceChip(
                label: Text('${plot.name} · ${Formatters.area(plot.areaValue, plot.areaUnit)}'),
                selected: _plot?.id == plot.id,
                onSelected: (_) {
                  setState(() {
                    _plot = plot;
                    _soilType = plot.soilType;
                    if (plot.cropId != null) {
                      _cropId = plot.cropId!;
                      _loadCropTargets();
                    }
                    _syncPlotFields();
                    _stepError = null;
                  });
                },
              ),
          ],
        ),
      const SizedBox(height: AppSpace.lg),
      Row(
        children: [
          Icon(
            _plot == null ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: _plot == null ? AppColors.leaf : AppColors.tertiary,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(strings.t('calc.plot.new'), style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
      const SizedBox(height: AppSpace.lg),
      if (_plot == null) ...[
        NumberField(
          label: strings.t('calc.area.label'),
          controller: _areaController,
          hint: '0.5',
          suffix: UnitLabels.area[_areaUnit],
          error: _step == 0 ? null : null,
          onChanged: (_) => setState(() => _stepError = null),
        ),
        const SizedBox(height: AppSpace.md),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final unit in AreaUnit.values)
              ChoiceChip(
                label: Text(UnitLabels.areaLong[unit]!),
                selected: _areaUnit == unit,
                onSelected: (value) => setState(() => _areaUnit = unit),
              ),
          ],
        ),
      ],
      const SizedBox(height: AppSpace.xl),
      Text(strings.t('calc.crop.choose'), style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpace.md),
      SearchField(
        controller: _cropSearchController,
        hint: strings.t('calc.crop.search'),
        onChanged: (value) => setState(() => _cropQuery = value),
      ),
      const SizedBox(height: AppSpace.md),
      if (crops.isEmpty)
        Callout(message: strings.t('library.crops.empty.body'), tone: CalloutTone.warning)
      else
        Wrap(
          spacing: AppSpace.md,
          runSpacing: AppSpace.md,
          children: [
            for (final crop in crops)
              ChoiceChip(
                avatar: Icon(crop.icon, size: 17, color: AppColors.forest),
                label: Text(crop.name),
                selected: _cropId == crop.id,
                onSelected: (_) {
                  setState(() {
                    _cropId = crop.id;
                    _loadCropTargets();
                    _stepError = null;
                  });
                },
              ),
          ],
        ),
    ];
  }

  List<Widget> _soilStep(Strings strings, AppState state, ThemeData theme) {
    return [
      Text(strings.t('calc.area.label'), style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpace.md),
      if (_plot != null)
        AppCard(
          child: Row(
            children: [
              const IconSurface(icon: Icons.grid_view_rounded),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_plot!.name, style: theme.textTheme.titleSmall),
                    Text(
                      '${Formatters.area(_plot!.areaValue, _plot!.areaUnit)} · ${Formatters.hectares(_plot!.areaHectares)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
              Text(
                Formatters.hectares(_areaHectares),
                style: theme.textTheme.titleMedium?.copyWith(color: AppColors.forest),
              ),
            ],
          ),
        )
      else ...[
        NumberField(
          label: strings.t('calc.area.label'),
          controller: _areaController,
          hint: '0.5',
          suffix: UnitLabels.area[_areaUnit],
          onChanged: (_) => setState(() => _stepError = null),
        ),
        const SizedBox(height: AppSpace.md),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final unit in AreaUnit.values)
              ChoiceChip(
                label: Text(UnitLabels.areaLong[unit]!),
                selected: _areaUnit == unit,
                onSelected: (value) => setState(() => _areaUnit = unit),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        LabeledField(
          label: strings.t('calc.soil.label'),
          child: Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final type in SoilType.values)
                ChoiceChip(
                  label: Text(UnitLabels.soil[type]!),
                  selected: _soilType == type,
                  onSelected: (_) => setState(() => _soilType = type),
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: AppSpace.lg),
      NumberField(
        label: strings.t('calc.soil.test'),
        hint: '0',
        suffix: 'kg/ha',
        controller: _soilTestController,
        onChanged: (value) => setState(() {}),
      ),
      if (_soilTestCredit > 0) ...[
        const SizedBox(height: AppSpace.md),
        Callout(
          message: strings.tf('calc.soil.test.credit', {
            'value': Formatters.number(_soilTestCredit, decimals: 0),
            'remaining': Formatters.number(_effectiveTargets.n, decimals: 0),
          }),
          tone: CalloutTone.info,
        ),
      ],
      const SizedBox(height: AppSpace.md),
      Callout(message: strings.t('calc.soil.reminder'), tone: CalloutTone.earth),
      const SizedBox(height: AppSpace.lg),
      LabeledField(
        label: strings.t('calc.notes'),
        hint: strings.t('common.optional'),
        child: TextFormField(
          controller: _notesController,
          style: AppInputs.text,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
      ),
    ];
  }

  List<Widget> _nutrientStep(Strings strings, AppState state, ThemeData theme) {
    final crop = state.cropById(_cropId);
    final fields = [
      (NutrientKind.nitrogen, 'calc.target.n', 'calc.target.explain.n'),
      (NutrientKind.phosphate, 'calc.target.p', 'calc.target.explain.p'),
      (NutrientKind.potash, 'calc.target.k', 'calc.target.explain.k'),
    ];
    return [
      Text(strings.t('calc.target.title'), style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpace.xs),
      Text(strings.t('calc.target.subtitle'), style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.secondary)),
      const SizedBox(height: AppSpace.lg),
      if (crop != null && crop.provenance == Provenance.demonstration) ...[
        Callout(message: strings.t('calc.target.provenance.warning'), tone: CalloutTone.warning),
        const SizedBox(height: AppSpace.lg),
      ],
      for (final field in fields) ...[
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(strings.t(field.$2), style: theme.textTheme.titleSmall)),
                  SizedBox(
                    width: 110,
                    child: TextFormField(
                      initialValue: field.$1 == NutrientKind.nitrogen
                          ? _targets.n.toString()
                          : field.$1 == NutrientKind.phosphate
                              ? _targets.p2o5.toString()
                              : _targets.k2o.toString(),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.right,
                      style: AppInputs.text,
                      onChanged: (value) {
                        final parsed = double.tryParse(value.replaceAll(',', '.')) ?? 0;
                        setState(() {
                          _targets = switch (field.$1) {
                            NutrientKind.nitrogen => _targets.copyWith(n: parsed),
                            NutrientKind.phosphate => _targets.copyWith(p2o5: parsed),
                            NutrientKind.potash => _targets.copyWith(k2o: parsed),
                          };
                        });
                      },
                      decoration: const InputDecoration(
                        suffixText: 'kg/ha',
                        contentPadding: EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                strings.t(field.$3),
                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
      ],
      if (crop != null) ...[
        Callout(
          message: strings.tf('calc.target.source', {'source': crop.source}),
          tone: CalloutTone.neutral,
        ),
        const SizedBox(height: AppSpace.lg),
        SecondaryButton(
          label: '${strings.t('common.reset')} · ${crop.name}',
          icon: Icons.restart_alt_rounded,
          onPressed: () => setState(() => _targets = crop.target),
        ),
      ],
    ];
  }

  List<Widget> _productStep(Strings strings, AppState state, ThemeData theme) {
    final available =
        state.products.where((product) => !product.disabled).toList();
    if (available.isEmpty) {
      return [
        EmptyState(
          title: strings.t('library.empty.title'),
          body: strings.t('library.empty.body'),
          icon: Icons.inventory_2_outlined,
        ),
      ];
    }
    return [
      Row(
        children: [
          Expanded(
            child: Text(strings.t('calc.products.title'), style: theme.textTheme.titleMedium),
          ),
          Text(
            strings.tf('calc.products.count', {'count': _selectedProductIds.length.toString()}),
            style: theme.textTheme.labelMedium?.copyWith(color: AppColors.leaf),
          ),
        ],
      ),
      const SizedBox(height: AppSpace.xs),
      Text(strings.t('calc.products.hint'), style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary)),
      const SizedBox(height: AppSpace.md),
      Row(
        children: [
          QuietButton(
            label: strings.t('calc.products.all'),
            onPressed: () => setState(() {
              _selectedProductIds
                ..clear()
                ..addAll(available.map((product) => product.id));
            }),
          ),
          QuietButton(
            label: strings.t('calc.products.none'),
            onPressed: () => setState(() => _selectedProductIds.clear()),
          ),
        ],
      ),
      const SizedBox(height: AppSpace.sm),
      for (final product in available)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.md),
          child: ProductSelectTile(
            product: product,
            selected: _selectedProductIds.contains(product.id),
            currency: state.settings.currency,
            onToggle: () => setState(() {
              if (!_selectedProductIds.remove(product.id)) _selectedProductIds.add(product.id);
              _stepError = null;
            }),
          ),
        ),
    ];
  }

  List<Widget> _reviewStep(Strings strings, AppState state, ThemeData theme) {
    final crop = state.cropById(_cropId);
    final products =
        state.products.where((product) => _selectedProductIds.contains(product.id)).toList();
    return [
      Text(strings.t('calc.review.title'), style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpace.lg),
      AppCard(
        child: Column(
          children: [
            KeyValueRow(label: strings.t('calc.review.plot'), value: _plot?.name ?? strings.t('calc.plot.unsavedName')),
            KeyValueRow(label: strings.t('calc.review.area'), value: '$_areaLabel (${Formatters.hectares(_areaHectares)})'),
            KeyValueRow(label: strings.t('calc.review.crop'), value: crop?.name ?? ''),
            KeyValueRow(label: strings.t('plots.soil'), value: UnitLabels.soil[_soilType] ?? ''),
            KeyValueRow(
              label: strings.t('calc.target.n'),
              value: '${_effectiveTargets.n.toStringAsFixed(0)} kg/ha',
            ),
            KeyValueRow(
              label: strings.t('calc.target.p'),
              value: '${_effectiveTargets.p2o5.toStringAsFixed(0)} kg/ha',
            ),
            KeyValueRow(
              label: strings.t('calc.target.k'),
              value: '${_effectiveTargets.k2o.toStringAsFixed(0)} kg/ha',
            ),
            if (_soilTestCredit > 0)
              KeyValueRow(
                label: strings.t('calc.review.credit'),
                value: '-${Formatters.number(_soilTestCredit, decimals: 0)} kg/ha N',
              ),
            KeyValueRow(label: strings.t('calc.review.products'), value: '${products.length}'),
          ],
        ),
      ),
      const SizedBox(height: AppSpace.md),
      for (final product in products)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
            child: Row(
              children: [
                Icon(
                  product.availability == Availability.available
                      ? Icons.check_circle_outline_rounded
                      : Icons.warning_amber_rounded,
                  size: 18,
                  color: product.availability == Availability.available
                      ? AppColors.leaf
                      : AppColors.warning,
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text('${product.name} ${product.label}', style: theme.textTheme.bodyMedium),
                ),
                Text(
                  product.hasPrice
                      ? Formatters.currency(product.pricePerBag, product.currency)
                      : strings.t('library.product.noPrice'),
                  style: theme.textTheme.labelMedium?.copyWith(color: AppColors.secondary),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: AppSpace.md),
      if (crop?.provenance == Provenance.demonstration)
        Callout(message: strings.t('calc.target.provenance.warning'), tone: CalloutTone.warning),
    ];
  }

  Widget _footer(Strings strings) {
    final isLast = _step == _stepKeys.length - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.lg, AppSpace.lg),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          if (_step > 0)
            Expanded(
              child: SecondaryButton(
                label: strings.t('common.back'),
                icon: Icons.arrow_back_rounded,
                onPressed: _back,
              ),
            )
          else
            Expanded(
              child: SecondaryButton(
                label: strings.t('common.cancel'),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: PrimaryButton(
              label: isLast ? strings.t('calc.review.action') : strings.t('common.next'),
              icon: isLast ? Icons.calculate_outlined : Icons.arrow_forward_rounded,
              loading: _calculating,
              onPressed: _next,
            ),
          ),
        ],
      ),
    );
  }
}

class ProductSelectTile extends StatelessWidget {
  const ProductSelectTile({
    super.key,
    required this.product,
    required this.selected,
    required this.currency,
    required this.onToggle,
  });

  final FertiliserProduct product;
  final bool selected;
  final Currency currency;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    return AppCard(
      onTap: onToggle,
      color: selected ? AppColors.white : AppColors.cream,
      borderColor: selected ? AppColors.leaf : AppColors.divider,
      child: Row(
        children: [
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: selected ? AppColors.leaf : AppColors.tertiary,
            size: 24,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('${product.name} ${product.label}', style: theme.textTheme.titleSmall),
                    ),
                    if (product.pricing == Provenance.demonstration)
                      const StatusBadge(
                        label: 'Demo price',
                        color: AppColors.terracotta,
                        background: AppColors.terracottaSoft,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${product.type} · ${product.bagSizeKg.toStringAsFixed(0)} kg bag',
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                ),
                const SizedBox(height: AppSpace.xs),
                Row(
                  children: [
                    Text(
                      product.hasPrice
                          ? '${Formatters.currency(product.pricePerBag, product.currency)} / bag'
                          : strings.t('library.product.noPrice'),
                      style: theme.textTheme.labelMedium?.copyWith(color: AppColors.forest),
                    ),
                    const Spacer(),
                    StatusBadge(
                      label: UnitLabels.availability[product.availability] ?? '',
                      color: product.availability == Availability.available
                          ? AppColors.leaf
                          : AppColors.warning,
                      background: product.availability == Availability.available
                          ? AppColors.limeSoft
                          : AppColors.warningSoft,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
