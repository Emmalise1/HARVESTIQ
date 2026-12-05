import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/surfaces.dart';
import '../data/app_state.dart';
import '../engine/units.dart';
import '../models/models.dart';

class PlotFormScreen extends StatefulWidget {
  const PlotFormScreen({super.key, this.plotId});

  final String? plotId;

  @override
  State<PlotFormScreen> createState() => _PlotFormScreenState();
}

class _PlotFormScreenState extends State<PlotFormScreen> {
  final _nameController = TextEditingController();
  final _areaController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  AreaUnit _areaUnit = AreaUnit.hectares;
  SoilType _soilType = SoilType.loamy;
  String? _cropId;
  DateTime? _plantingDate;
  DateTime? _harvestDate;
  String? _nameError;
  String? _areaError;

  Plot? _existing;

  bool get isEditing => widget.plotId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_existing == null && isEditing) {
      final state = context.read<AppState>();
      final plot = state.plotById(widget.plotId);
      if (plot != null) {
        _existing = plot;
        _nameController.text = plot.name;
        _areaController.text = plot.areaValue.toString();
        _areaUnit = plot.areaUnit;
        _soilType = plot.soilType;
        _cropId = plot.cropId;
        _plantingDate = plot.plantingDate;
        _harvestDate = plot.expectedHarvestDate;
        _locationController.text = plot.location;
        _notesController.text = plot.notes;
      }
    }
    if (!isEditing && _existing == null) {
      _areaUnit = context.read<AppState>().settings.areaUnit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool planting}) async {
    final initial = planting
        ? _plantingDate ?? DateTime.now()
        : _harvestDate ?? DateTime.now().add(const Duration(days: 120));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (planting) {
        _plantingDate = picked;
        if (_harvestDate != null && _harvestDate!.isBefore(picked)) _harvestDate = null;
      } else {
        _harvestDate = picked;
      }
    });
  }

  Future<void> _pickCrop() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final selected = await showOptionSheet<String>(
      context: context,
      title: strings.t('calc.crop.choose'),
      children: [
        OptionSheetTile(
          title: strings.t('common.none'),
          selected: _cropId == null,
          icon: Icons.close_rounded,
          onTap: () => Navigator.of(context).pop('none'),
        ),
        for (final crop in state.crops)
          OptionSheetTile(
            title: crop.name,
            subtitle: '${crop.target.n.toStringAsFixed(0)} N · ${crop.target.p2o5.toStringAsFixed(0)} P2O5 · ${crop.target.k2o.toStringAsFixed(0)} K2O',
            icon: crop.icon,
            selected: crop.id == _cropId,
            onTap: () => Navigator.of(context).pop(crop.id),
          ),
      ],
    );
    if (selected == null) return;
    setState(() => _cropId = selected == 'none' ? null : selected);
  }

  Future<void> _save() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    setState(() {
      _nameError = _nameController.text.trim().isEmpty ? strings.t('auth.error.name') : null;
      final areaValue = double.tryParse(_areaController.text.replaceAll(',', '.'));
      _areaError = areaValue == null ? strings.t('calc.error.area') : validateAreaValue(areaValue, _areaUnit);
    });
    if (_nameError != null || _areaError != null) return;

    final areaValue = double.parse(_areaController.text.replaceAll(',', '.'));
    if (isEditing && _existing != null) {
      final updated = _existing!.copyWith(
        name: _nameController.text.trim(),
        areaValue: areaValue,
        areaUnit: _areaUnit,
        soilType: _soilType,
        cropId: _cropId,
        plantingDate: _plantingDate,
        expectedHarvestDate: _harvestDate,
        location: _locationController.text.trim(),
        notes: _notesController.text.trim(),
        clearCrop: _cropId == null,
        clearPlantingDate: _plantingDate == null,
        clearHarvestDate: _harvestDate == null,
      );
      await state.updatePlot(updated);
    } else {
      final plot = Plot(
        id: state.newId(),
        ownerId: state.user?.id ?? 'guest',
        name: _nameController.text.trim(),
        areaValue: areaValue,
        areaUnit: _areaUnit,
        soilType: _soilType,
        cropId: _cropId,
        plantingDate: _plantingDate,
        expectedHarvestDate: _harvestDate,
        location: _locationController.text.trim(),
        notes: _notesController.text.trim(),
        isDemo: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await state.addPlot(plot);
    }
    if (!mounted) return;
    ToastNotification.show(context, strings.t('common.saved'));
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final strings = Strings.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: strings.t('plots.delete.title'),
      body: strings.t('plots.delete.body'),
      confirmLabel: strings.t('common.delete'),
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await context.read<AppState>().deletePlot(widget.plotId!);
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _toggleArchive() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final plot = state.plotById(widget.plotId);
    if (plot == null) return;
    await state.setPlotArchived(plot.id, !plot.archived);
    if (!mounted) return;
    ToastNotification.show(
      context,
      plot.archived ? strings.t('plots.unarchive.action') : strings.t('plots.archive.action'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final crop = state.cropById(_cropId);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t(isEditing ? 'plots.form.edit' : 'plots.form.new')),
        actions: [
          if (isEditing)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'archive') _toggleArchive();
                if (value == 'delete') _delete();
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'archive',
                  child: Text(strings.t(
                    (_existing?.archived ?? false) ? 'plots.unarchive.action' : 'plots.archive.action',
                  )),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(strings.t('plots.delete.action')),
                ),
              ],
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
                LabeledField(
                  label: strings.t('plots.title'),
                  requiredField: true,
                  error: _nameError,
                  child: TextFormField(
                    controller: _nameController,
                    style: AppInputs.text,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                NumberField(
                  label: strings.t('plots.area'),
                  requiredField: true,
                  controller: _areaController,
                  error: _areaError,
                  hint: '0.5',
                  suffix: UnitLabels.area[_areaUnit],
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
                        onSelected: (_) => setState(() => _areaUnit = unit),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('plots.crop'),
                  child: InkWell(
                    onTap: _pickCrop,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        suffixIcon: Icon(Icons.expand_more_rounded),
                      ),
                      child: Row(
                        children: [
                          Icon(crop?.icon ?? Icons.spa_rounded, size: 20, color: AppColors.leaf),
                          const SizedBox(width: AppSpace.sm),
                          Text(
                            crop?.name ?? strings.t('plots.noCrop'),
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('plots.soil'),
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
                const SizedBox(height: AppSpace.lg),
                Row(
                  children: [
                    Expanded(
                      child: _DateCard(
                        label: strings.t('plots.planting'),
                        value: _plantingDate,
                        onTap: () => _pickDate(planting: true),
                        onClear: _plantingDate == null
                            ? null
                            : () => setState(() => _plantingDate = null),
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: _DateCard(
                        label: strings.t('plots.harvest'),
                        value: _harvestDate,
                        onTap: () => _pickDate(planting: false),
                        onClear: _harvestDate == null
                            ? null
                            : () => setState(() => _harvestDate = null),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('plots.location'),
                  hint: strings.t('common.optional'),
                  child: TextFormField(
                    controller: _locationController,
                    style: AppInputs.text,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.place_outlined)),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('plots.notes'),
                  hint: strings.t('common.optional'),
                  child: TextFormField(
                    controller: _notesController,
                    style: AppInputs.text,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                Callout(tone: CalloutTone.earth, message: strings.t('plots.photo.hint')),
                const SizedBox(height: AppSpace.xl),
                PrimaryButton(
                  label: strings.t('common.save'),
                  icon: Icons.check_rounded,
                  onPressed: _save,
                ),
                const SizedBox(height: AppSpace.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today_rounded,
            size: 17,
            color: value == null ? AppColors.tertiary : AppColors.forest,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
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
          ),
          InkWell(
            onTap: value == null ? onTap : onClear,
            child: Icon(
              value == null ? Icons.edit_calendar_rounded : Icons.close_rounded,
              size: value == null ? 17 : 16,
              color: value == null ? AppColors.leaf : AppColors.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}
