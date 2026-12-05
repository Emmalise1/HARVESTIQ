import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/app_state.dart';
import '../../models/models.dart';

class CropLibraryScreen extends StatefulWidget {
  const CropLibraryScreen({super.key});

  @override
  State<CropLibraryScreen> createState() => _CropLibraryScreenState();
}

class _CropLibraryScreenState extends State<CropLibraryScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final state = context.watch<AppState>();
    final query = _query.trim().toLowerCase();
    final crops = state.crops
        .where((crop) => query.isEmpty || crop.name.toLowerCase().contains(query))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('library.crop.title'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CropFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: Text(strings.t('library.addCrop')),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.md),
              child: SearchField(
                controller: _searchController,
                hint: strings.t('library.search'),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: crops.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      child: EmptyState(
                        title: strings.t('library.crops.empty.title'),
                        body: strings.t('library.crops.empty.body'),
                        icon: Icons.spa_rounded,
                        actionLabel: strings.t('library.addCrop'),
                        onAction: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const CropFormScreen()),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, 96),
                      itemCount: crops.length,
                      itemBuilder: (context, index) => _CropCard(crop: crops[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropCard extends StatelessWidget {
  const _CropCard({required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);

    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CropFormScreen(cropId: crop.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconSurface(
                icon: crop.icon,
                color: AppColors.leaf,
                background: AppColors.limeSoft,
                size: 42,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(crop.name, style: theme.textTheme.titleMedium),
                    Text(
                      '${crop.stages.length} ${strings.t('library.crop.stages').toLowerCase()}',
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
              if (crop.provenance == Provenance.verified)
                StatusBadge(label: UnitLabels.provenance[Provenance.verified]!, color: AppColors.leaf)
              else
                const DemoBadge(),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              StatusBadge(
                label: 'N ${crop.target.n.toStringAsFixed(0)} kg/ha',
                color: AppColors.forest,
                background: AppColors.sage,
              ),
              StatusBadge(
                label: 'P2O5 ${crop.target.p2o5.toStringAsFixed(0)} kg/ha',
                color: AppColors.forest,
                background: AppColors.sage,
              ),
              StatusBadge(
                label: 'K2O ${crop.target.k2o.toStringAsFixed(0)} kg/ha',
                color: AppColors.forest,
                background: AppColors.sage,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          const Divider(),
          KeyValueRow(label: strings.t('library.crop.source'), value: crop.source),
          if (crop.region.isNotEmpty)
            KeyValueRow(label: strings.t('library.crop.region'), value: crop.region),
          KeyValueRow(label: strings.t('library.crop.version'), value: crop.version),
        ],
      ),
    );
  }
}

class CropFormScreen extends StatefulWidget {
  const CropFormScreen({super.key, this.cropId});

  final String? cropId;

  @override
  State<CropFormScreen> createState() => _CropFormScreenState();
}

class _CropFormScreenState extends State<CropFormScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _nController;
  late final TextEditingController _pController;
  late final TextEditingController _kController;
  late final TextEditingController _sourceController;
  late final TextEditingController _regionController;
  late final TextEditingController _notesController;
  final List<GrowthStage> _stages = [];
  Provenance _provenance = Provenance.demonstration;
  String? _error;
  Crop? _existing;

  bool get isEditing => widget.cropId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_existing != null) return;
    final state = context.read<AppState>();
    final matches = state.crops.where((crop) => crop.id == widget.cropId).toList();
    if (matches.isEmpty) return;
    final crop = matches.first;
    _existing = crop;
    _nameController.text = crop.name;
    _nController.text = crop.target.n.toString();
    _pController.text = crop.target.p2o5.toString();
    _kController.text = crop.target.k2o.toString();
    _sourceController.text = crop.source;
    _regionController.text = crop.region;
    _notesController.text = crop.notes;
    _provenance = crop.provenance;
    _stages.addAll(crop.stages);
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _nController = TextEditingController();
    _pController = TextEditingController();
    _kController = TextEditingController();
    _sourceController = TextEditingController();
    _regionController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _sourceController.dispose();
    _regionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double _value(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;

  double _nutrientShareTotal(String nutrient) {
    var total = 0.0;
    for (final stage in _stages) {
      total += switch (nutrient) {
        'p' => stage.pShare,
        'k' => stage.kShare,
        _ => stage.nShare,
      };
    }
    return total;
  }

  void _editStage(int index, GrowthStage updated) {
    setState(() => _stages[index] = updated);
  }

  Future<void> _editStageSheet(int index) async {
    final strings = Strings.of(context);
    final stage = index < 0 ? null : _stages[index];
    final nameController = TextEditingController(text: stage?.name ?? '');
    final dayController = TextEditingController(text: (stage?.dayAfterPlanting ?? 0).toString());
    final nController = TextEditingController(text: ((stage?.nShare ?? 0) * 100).toStringAsFixed(0));
    final pController = TextEditingController(text: ((stage?.pShare ?? 0) * 100).toStringAsFixed(0));
    final kController = TextEditingController(text: ((stage?.kShare ?? 0) * 100).toStringAsFixed(0));
    final methodController = TextEditingController(text: stage?.method ?? '');

    await showOptionSheet<void>(
      context: context,
      title: index < 0 ? strings.t('library.crop.stage.add') : strings.t('common.edit'),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabeledField(
                label: strings.t('library.crop.stage.name'),
                child: TextFormField(
                  controller: nameController,
                  style: AppInputs.text,
                  decoration: const InputDecoration(hintText: 'Top dressing'),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              NumberField(label: strings.t('library.crop.stage.day'), controller: dayController),
              const SizedBox(height: AppSpace.md),
              Row(
                children: [
                  Expanded(
                    child: NumberField(label: 'N %', controller: nController),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: NumberField(label: 'P %', controller: pController),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: NumberField(label: 'K %', controller: kController),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              LabeledField(
                label: strings.t('library.crop.stage.method'),
                child: TextFormField(
                  controller: methodController,
                  maxLines: 2,
                  style: AppInputs.text,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              PrimaryButton(
                label: strings.t('common.save'),
                onPressed: () {
                  final updated = GrowthStage(
                    key: stage?.key ??
                        'stage-${DateTime.now().millisecondsSinceEpoch}',
                    name: nameController.text.trim().isEmpty
                        ? strings.t('common.notSet')
                        : nameController.text.trim(),
                    dayAfterPlanting: int.tryParse(dayController.text) ?? 0,
                    nShare: (double.tryParse(nController.text) ?? 0) / 100,
                    pShare: (double.tryParse(pController.text) ?? 0) / 100,
                    kShare: (double.tryParse(kController.text) ?? 0) / 100,
                    method: methodController.text.trim(),
                  );
                  if (index < 0) {
                    setState(() => _stages.add(updated));
                  } else {
                    _editStage(index, updated);
                  }
                  Navigator.of(context).pop();
                },
              ),
              if (index >= 0)
                TextButton(
                  onPressed: () {
                    setState(() => _stages.removeAt(index));
                    Navigator.of(context).pop();
                  },
                  child: Text(strings.t('common.delete')),
                ),
              const SizedBox(height: AppSpace.lg),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    final strings = Strings.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: strings.t('library.crop.delete.title'),
      body: strings.t('library.crop.delete.body'),
      confirmLabel: strings.t('common.delete'),
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await context.read<AppState>().deleteCrop(widget.cropId!);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    if (_nameController.text.trim().isEmpty) {
      setState(() => _error = strings.t('auth.error.name'));
      return;
    }
    final n = _value(_nController);
    final p = _value(_pController);
    final k = _value(_kController);
    if (n < 0 || p < 0 || k < 0 || n > 500 || p > 500 || k > 500) {
      setState(() => _error = strings.t('library.error.percentage'));
      return;
    }
    final crop = Crop(
      id: _existing?.id ?? state.newId(),
      name: _nameController.text.trim(),
      photoAsset: _existing?.photoAsset ?? '',
      iconKey: _existing?.iconKey ?? 'spa',
      target: NutrientTarget(n: n, p2o5: p, k2o: k),
      stages: List.of(_stages),
      source: _sourceController.text.trim().isEmpty
          ? strings.t('common.notSet')
          : _sourceController.text.trim(),
      provenance: _provenance,
      region: _regionController.text.trim(),
      notes: _notesController.text.trim(),
      version: _existing?.version ?? '1.0',
      updatedAt: DateTime.now(),
    );
    await state.saveCrop(crop);
    if (!mounted) return;
    ToastNotification.show(context, strings.t('library.saved'));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final nTotal = _nutrientShareTotal('n');
    final pTotal = _nutrientShareTotal('p');
    final kTotal = _nutrientShareTotal('k');
    final sharesValid =
        (nTotal - 1).abs() < 0.001 && (pTotal - 1).abs() < 0.001 && (kTotal - 1).abs() < 0.001;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t(isEditing ? 'common.edit' : 'library.addCrop')),
        actions: [
          if (isEditing)
            IconButton(
              tooltip: strings.t('common.delete'),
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
                  label: strings.t('calc.crop.label'),
                  requiredField: true,
                  child: TextFormField(
                    controller: _nameController,
                    style: AppInputs.text,
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                Text(strings.t('library.crop.target'), style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpace.md),
                Row(
                  children: [
                    Expanded(
                      child: NumberField(label: strings.t('calc.target.n'), controller: _nController, suffix: 'kg/ha'),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: NumberField(label: strings.t('calc.target.p'), controller: _pController, suffix: 'kg/ha'),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: NumberField(label: strings.t('calc.target.k'), controller: _kController, suffix: 'kg/ha'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xl),
                Row(
                  children: [
                    Expanded(child: Text(strings.t('library.crop.stages'), style: theme.textTheme.titleSmall)),
                    TextButton.icon(
                      onPressed: () => _editStageSheet(-1),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(strings.t('common.add')),
                    ),
                  ],
                ),
                if (_stages.isEmpty)
                  Callout(message: strings.t('library.crop.shares'), tone: CalloutTone.neutral)
                else ...[
                  for (var index = 0; index < _stages.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.sm),
                      child: AppCard(
                        onTap: () => _editStageSheet(index),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.md,
                          vertical: AppSpace.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(_stages[index].name, style: theme.textTheme.titleSmall),
                                ),
                                Text(
                                  'D+${_stages[index].dayAfterPlanting}',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'N ${(_stages[index].nShare * 100).toStringAsFixed(0)}% · '
                              'P ${(_stages[index].pShare * 100).toStringAsFixed(0)}% · '
                              'K ${(_stages[index].kShare * 100).toStringAsFixed(0)}%',
                              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                            ),
                            if (_stages[index].method.isNotEmpty)
                              Text(
                                _stages[index].method,
                                style: theme.textTheme.labelSmall,
                              ),
                          ],
                        ),
                      ),
                    ),
                  Callout(
                    tone: sharesValid ? CalloutTone.success : CalloutTone.warning,
                    message: sharesValid
                        ? strings.tf('library.crop.shares.ok', {'value': '100'})
                        : '${strings.t('library.crop.shares')} '
                            'N ${nTotal.toStringAsFixed(0)}% · P ${pTotal.toStringAsFixed(0)}% · K ${kTotal.toStringAsFixed(0)}%',
                  ),
                ],
                const SizedBox(height: AppSpace.xl),
                LabeledField(
                  label: strings.t('library.crop.source'),
                  child: TextFormField(
                    controller: _sourceController,
                    maxLines: 2,
                    style: AppInputs.text,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('library.crop.region'),
                  child: TextFormField(
                    controller: _regionController,
                    style: AppInputs.text,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('library.crop.notes'),
                  hint: strings.t('common.optional'),
                  child: TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    style: AppInputs.text,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                LabeledField(
                  label: strings.t('library.product.pricing'),
                  child: Wrap(
                    spacing: AppSpace.sm,
                    children: [
                      for (final provenance in Provenance.values)
                        ChoiceChip(
                          label: Text(UnitLabels.provenance[provenance]!),
                          selected: _provenance == provenance,
                          onSelected: (_) => setState(() => _provenance = provenance),
                        ),
                    ],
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
