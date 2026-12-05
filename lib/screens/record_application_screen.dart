import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import 'home_shell.dart';

class RecordApplicationScreen extends StatefulWidget {
  const RecordApplicationScreen({
    super.key,
    this.scheduleEntry,
    this.calculation,
    this.preselectedPlotId,
    this.existingRecord,
  });

  final ScheduleEntry? scheduleEntry;
  final CalculationRecord? calculation;
  final String? preselectedPlotId;
  final ApplicationRecord? existingRecord;

  @override
  State<RecordApplicationScreen> createState() => _RecordApplicationScreenState();
}

class _RecordApplicationScreenState extends State<RecordApplicationScreen> {
  String? _plotId;
  String? _productId;
  String _stageName = '';
  double _plannedKg = 0;
  final _actualController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _date = DateTime.now();
  String? _error;
  bool _saving = false;

  bool get isEditing => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final record = widget.existingRecord;
    if (record != null) {
      _plotId = record.plotId;
      _productId = record.productId;
      _stageName = record.stageName;
      _plannedKg = record.plannedKg;
      _actualController.text = record.actualKg.toString();
      _notesController.text = record.notes;
      _date = record.date;
      return;
    }
    _plotId = widget.preselectedPlotId ?? widget.scheduleEntry?.plotId ?? widget.calculation?.plotId;
    _productId = widget.scheduleEntry?.productId ??
        (widget.calculation?.lines.isNotEmpty ?? false ? widget.calculation!.lines.first.productId : null);
    _stageName = widget.scheduleEntry?.stageName ?? widget.calculation?.cropName ?? '';
    _plannedKg = widget.scheduleEntry?.quantityKg ?? 0;
    _actualController.text = _plannedKg > 0 ? _plannedKg.toStringAsFixed(2) : '';
    if (widget.scheduleEntry != null) _date = widget.scheduleEntry!.date;
    if (_plotId == null && state.activePlots.length == 1) {
      _plotId = state.activePlots.first.id;
    }
  }

  @override
  void dispose() {
    _actualController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPlot() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final selected = await showOptionSheet<String>(
      context: context,
      title: strings.t('record.error.plot'),
      children: [
        for (final plot in state.activePlots)
          OptionSheetTile(
            title: plot.name,
            subtitle: Formatters.area(plot.areaValue, plot.areaUnit),
            selected: plot.id == _plotId,
            onTap: () => Navigator.of(context).pop(plot.id),
          ),
      ],
    );
    if (selected != null) setState(() => _plotId = selected);
  }

  Future<void> _pickProduct() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final selected = await showOptionSheet<String>(
      context: context,
      title: strings.t('library.fertiliser.title'),
      children: [
        for (final product in state.products.where((product) => !product.disabled))
          OptionSheetTile(
            title: '${product.name} ${product.label}',
            subtitle: product.hasPrice
                ? Formatters.currency(product.pricePerBag, product.currency)
                : strings.t('library.product.noPrice'),
            selected: product.id == _productId,
            onTap: () => Navigator.of(context).pop(product.id),
          ),
      ],
    );
    if (selected == null) return;
    final product = state.productById(selected);
    setState(() {
      _productId = selected;
      if (_stageName.isEmpty && product != null) _stageName = product.type;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final actual = double.tryParse(_actualController.text.replaceAll(',', '.'));
    setState(() => _error = null);
    if (_plotId == null) {
      setState(() => _error = strings.t('record.error.plot'));
      return;
    }
    if (actual == null || actual < 0 || !actual.isFinite) {
      setState(() => _error = strings.t('record.error.actual'));
      return;
    }
    if (_productId == null) {
      setState(() => _error = strings.t('record.error.product'));
      return;
    }
    final plot = state.plotById(_plotId);
    final product = state.productById(_productId);
    if (plot == null || product == null) return;

    setState(() => _saving = true);

    if (isEditing) {
      final updated = widget.existingRecord!.copyWith(
        actualKg: actual,
        date: _date,
        notes: _notesController.text.trim(),
      );
      await state.updateApplication(updated);
    } else {
      await state.recordApplication(
        scheduleEntry: widget.scheduleEntry,
        plot: plot,
        cropName: state.cropById(plot.cropId)?.name ?? plot.name,
        product: product,
        stageName: _stageName.isEmpty ? product.type : _stageName,
        plannedKg: _plannedKg,
        actualKg: actual,
        date: _date,
        notes: _notesController.text.trim(),
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);
    if (isEditing) {
      ToastNotification.show(context, strings.t('common.saved'));
      Navigator.of(context).pop();
      return;
    }
    await _showComparison(
      planned: _plannedKg,
      actual: actual,
      strings: strings,
      weightUnit: state.settings.weightUnit,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _showComparison({
    required double planned,
    required double actual,
    required Strings strings,
    required WeightUnit weightUnit,
  }) async {
    final difference = actual - planned;
    final completion = planned > 0 ? (actual / planned) : 0.0;
    final tone = difference > 0.001
        ? CalloutTone.warning
        : difference < -0.001
            ? CalloutTone.info
            : CalloutTone.success;
    final message = difference > 0.001
        ? strings.t('record.over')
        : difference < -0.001
            ? strings.t('record.under')
            : strings.t('record.onPlan');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpace.xl,
            right: AppSpace.xl,
            top: AppSpace.xl,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpace.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.t('record.compare.title'), style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpace.lg),
              AppCard(
                child: Column(
                  children: [
                    KeyValueRow(
                      label: strings.t('record.compare.recommended'),
                      value: Formatters.kilograms(planned, unit: weightUnit),
                      emphasised: true,
                    ),
                    KeyValueRow(
                      label: strings.t('record.compare.actual'),
                      value: Formatters.kilograms(actual, unit: weightUnit),
                      emphasised: true,
                    ),
                    KeyValueRow(
                      label: strings.t('record.compare.difference'),
                      value:
                          '${difference >= 0 ? '+' : ''}${Formatters.kilograms(difference, unit: weightUnit)}',
                    ),
                    if (planned > 0)
                      KeyValueRow(
                        label: strings.t('results.coverage.covered'),
                        value: Formatters.percent(completion),
                      ),
                    if (planned > actual)
                      KeyValueRow(
                        label: strings.t('record.compare.remaining'),
                        value: Formatters.kilograms(planned - actual, unit: weightUnit),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.md),
              Callout(message: message, tone: tone),
              const SizedBox(height: AppSpace.lg),
              PrimaryButton(
                label: strings.t('common.done'),
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final plot = state.plotById(_plotId);
    final product = state.productById(_productId);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t(isEditing ? 'record.edit.title' : 'record.title')),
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
                  label: strings.t('library.fertiliser.title'),
                  requiredField: true,
                  child: InkWell(
                    onTap: _pickProduct,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: InputDecorator(
                      decoration: const InputDecoration(suffixIcon: Icon(Icons.expand_more_rounded)),
                      child: Text(
                        product == null
                            ? strings.t('common.select')
                            : '${product.name} ${product.label}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('record.stage'),
                  child: TextFormField(
                    initialValue: _stageName,
                    style: AppInputs.text,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (value) => _stageName = value,
                    decoration: const InputDecoration(),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                if (_plannedKg > 0) ...[
                  AppCard(
                    color: AppColors.cream,
                    child: Row(
                      children: [
                        const Icon(Icons.assignment_outlined, color: AppColors.forest, size: 20),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Text(strings.t('record.planned'), style: theme.textTheme.bodyMedium),
                        ),
                        Text(
                          Formatters.kilograms(_plannedKg, unit: state.settings.weightUnit),
                          style: theme.textTheme.titleMedium?.copyWith(color: AppColors.forest),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                ],
                NumberField(
                  label: strings.t('record.actual'),
                  requiredField: true,
                  controller: _actualController,
                  suffix: strings.t('common.kilograms'),
                  hint: '0.00',
                  error: _error != null && _error == strings.t('record.error.actual') ? _error : null,
                  onChanged: (_) => setState(() => _error = null),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('record.date'),
                  child: AppCard(
                    onTap: _pickDate,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.forest),
                        const SizedBox(width: AppSpace.sm),
                        Text(Formatters.date(_date), style: theme.textTheme.bodyLarge),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('record.notes'),
                  hint: strings.t('common.optional'),
                  child: TextFormField(
                    controller: _notesController,
                    style: AppInputs.text,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                PrimaryButton(
                  label: strings.t(isEditing ? 'common.save' : 'record.save'),
                  icon: Icons.check_rounded,
                  loading: _saving,
                  onPressed: _save,
                ),
                const SizedBox(height: AppSpace.md),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeShell()),
                      (route) => route.isFirst,
                    ),
                    child: Text(strings.t('common.close')),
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
