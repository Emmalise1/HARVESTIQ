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
import '../../models/models.dart';

class FertiliserLibraryScreen extends StatefulWidget {
  const FertiliserLibraryScreen({super.key});

  @override
  State<FertiliserLibraryScreen> createState() => _FertiliserLibraryScreenState();
}

class _FertiliserLibraryScreenState extends State<FertiliserLibraryScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _filter = 'all';

  static const _filters = ['all', 'selected', 'disabled'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FertiliserProduct> _filtered(AppState state) {
    final query = _query.trim().toLowerCase();
    return state.products.where((product) {
      final matchesFilter = switch (_filter) {
        'selected' => product.selected && !product.disabled,
        'disabled' => product.disabled,
        _ => true,
      };
      final matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.type.toLowerCase().contains(query) ||
          product.label.contains(query);
      return matchesFilter && matchesQuery;
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final state = context.watch<AppState>();
    final products = _filtered(state);

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('library.fertiliser.title'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FertiliserFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: Text(strings.t('library.add')),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              child: FilterChips<String>(
                options: _filters,
                selected: _filter,
                labelOf: (value) => strings.t('library.filter.$value'),
                onSelected: (value) => setState(() => _filter = value),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Expanded(
              child: products.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      child: EmptyState(
                        title: strings.t('library.empty.title'),
                        body: strings.t('library.empty.body'),
                        icon: Icons.inventory_2_outlined,
                        actionLabel: strings.t('library.add'),
                        onAction: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const FertiliserFormScreen()),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, 96),
                      itemCount: products.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: _ProductCard(product: products[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final FertiliserProduct product;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => FertiliserFormScreen(productId: product.id)),
      ),
      color: product.disabled ? AppColors.cream : AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconSurface(
                icon: Icons.grain_rounded,
                color: product.disabled ? AppColors.tertiary : AppColors.forest,
                background: product.disabled ? AppColors.sage : AppColors.limeSoft,
                size: 42,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: theme.textTheme.titleMedium),
                    Text(
                      product.type,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
              Switch(
                value: !product.disabled,
                onChanged: (value) => state.saveProduct(
                  product.copyWith(disabled: !value, updatedAt: DateTime.now()),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              StatusBadge(
                label: strings.tf('library.product.composition', {
                  'n': product.nPercent.toStringAsFixed(0),
                  'p': product.p2o5Percent.toStringAsFixed(0),
                  'k': product.k2oPercent.toStringAsFixed(0),
                }),
                color: AppColors.forest,
                background: AppColors.sage,
              ),
              const SizedBox(width: AppSpace.sm),
              StatusBadge(
                label: '${product.bagSizeKg.toStringAsFixed(0)} kg',
                color: AppColors.forest,
                background: AppColors.cream,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          const Divider(),
          KeyValueRow(
            label: strings.t('library.product.price'),
            value: product.hasPrice
                ? '${Formatters.currency(product.pricePerBag, product.currency)} / ${product.bagSizeKg.toStringAsFixed(0)} kg'
                : strings.t('library.product.noPrice'),
            emphasised: true,
          ),
          if (product.hasPrice)
            KeyValueRow(
              label: strings.t('library.product.perKg'),
              value: Formatters.currency(product.pricePerKg, product.currency),
            ),
          if (product.supplier.isNotEmpty)
            KeyValueRow(label: strings.t('library.product.supplier'), value: product.supplier),
          KeyValueRow(label: strings.t('library.product.availability'), value: UnitLabels.availability[product.availability] ?? ''),
          const SizedBox(height: AppSpace.xs),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.xs,
            children: [
              StatusBadge(
                label: UnitLabels.provenance[product.pricing]!,
                color: product.pricing == Provenance.verified ? AppColors.leaf : AppColors.terracotta,
                background: product.pricing == Provenance.verified
                    ? AppColors.limeSoft
                    : AppColors.terracottaSoft,
              ),
              if (product.disabled)
                StatusBadge(
                  label: strings.t('library.product.disabled'),
                  color: AppColors.secondary,
                  background: AppColors.cream,
                ),
              if (product.selected && !product.disabled)
                StatusBadge(
                  label: strings.t('library.filter.selected'),
                  color: AppColors.info,
                  background: AppColors.infoSoft,
                ),
            ],
          ),
          if (product.disabled) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              strings.t('library.product.disabled.note'),
              style: theme.textTheme.labelSmall?.copyWith(color: AppColors.secondary),
            ),
          ],
        ],
      ),
    );
  }
}

class FertiliserFormScreen extends StatefulWidget {
  const FertiliserFormScreen({super.key, this.productId});

  final String? productId;

  @override
  State<FertiliserFormScreen> createState() => _FertiliserFormScreenState();
}

class _FertiliserFormScreenState extends State<FertiliserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _typeController;
  late final TextEditingController _nController;
  late final TextEditingController _pController;
  late final TextEditingController _kController;
  late final TextEditingController _bagController;
  late final TextEditingController _priceController;
  late final TextEditingController _supplierController;
  late final TextEditingController _notesController;

  Currency _currency = Currency.rwf;
  Availability _availability = Availability.available;
  Provenance _pricing = Provenance.demonstration;
  bool _selected = true;
  bool _disabled = false;
  String? _compositionError;

  bool get isEditing => widget.productId != null;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final existing = state.productById(widget.productId);
    _nameController = TextEditingController(text: existing?.name ?? '');
    _typeController = TextEditingController(text: existing?.type ?? '');
    _nController = TextEditingController(text: existing?.nPercent.toString() ?? '');
    _pController = TextEditingController(text: existing?.p2o5Percent.toString() ?? '');
    _kController = TextEditingController(text: existing?.k2oPercent.toString() ?? '');
    _bagController = TextEditingController(text: existing?.bagSizeKg.toString() ?? '50');
    _priceController = TextEditingController(text: existing?.pricePerBag.toString() ?? '');
    _supplierController = TextEditingController(text: existing?.supplier ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    if (existing != null) {
      _currency = existing.currency;
      _availability = existing.availability;
      _pricing = existing.pricing;
      _selected = existing.selected;
      _disabled = existing.disabled;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _bagController.dispose();
    _priceController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double _value(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;

  Future<void> _save() async {
    final strings = Strings.of(context);
    final state = context.read<AppState>();
    final n = _value(_nController);
    final p = _value(_pController);
    final k = _value(_kController);
    final bag = _value(_bagController);
    final price = _value(_priceController);

    setState(() {
      _compositionError = null;
      if (_nameController.text.trim().isEmpty) {
        _compositionError = strings.t('auth.error.name');
        return;
      }
      if (n < 0 || p < 0 || k < 0 || n > 100 || p > 100 || k > 100 || n + p + k > 100) {
        _compositionError = strings.t('library.error.percentage');
        return;
      }
      if (bag <= 0) {
        _compositionError = strings.t('library.error.bag');
        return;
      }
      if (price < 0) {
        _compositionError = strings.t('library.error.price');
      }
    });
    if (_compositionError != null) return;

    final existing = state.productById(widget.productId);
    final product = FertiliserProduct(
      id: existing?.id ?? state.newId(),
      name: _nameController.text.trim(),
      type: _typeController.text.trim().isEmpty ? 'Fertiliser' : _typeController.text.trim(),
      nPercent: n,
      p2o5Percent: p,
      k2oPercent: k,
      bagSizeKg: bag,
      pricePerBag: price,
      currency: _currency,
      supplier: _supplierController.text.trim(),
      availability: _availability,
      pricing: _pricing,
      selected: _selected,
      disabled: _disabled,
      notes: _notesController.text.trim(),
      updatedAt: DateTime.now(),
    );
    await state.saveProduct(product);
    if (!mounted) return;
    ToastNotification.show(context, strings.t('library.saved'));
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final strings = Strings.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: strings.t('library.product.delete.title'),
      body: strings.t('library.product.delete.body'),
      confirmLabel: strings.t('common.delete'),
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await context.read<AppState>().deleteProduct(widget.productId!);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t(isEditing ? 'common.edit' : 'library.add')),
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_compositionError != null) ...[
                    Callout(message: _compositionError!, tone: CalloutTone.danger),
                    const SizedBox(height: AppSpace.lg),
                  ],
                  LabeledField(
                    label: strings.t('library.product.name'),
                    requiredField: true,
                    child: TextFormField(
                      controller: _nameController,
                      style: AppInputs.text,
                      decoration: const InputDecoration(hintText: 'Urea'),
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  LabeledField(
                    label: strings.t('library.product.type'),
                    child: TextFormField(
                      controller: _typeController,
                      style: AppInputs.text,
                      decoration: const InputDecoration(hintText: 'Straight nitrogen'),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Text(strings.t('library.product.composition.title'), style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpace.md),
                  Row(
                    children: [
                      Expanded(
                        child: NumberField(label: strings.t('library.product.n'), controller: _nController, hint: '46'),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: NumberField(label: strings.t('library.product.p'), controller: _pController, hint: '0'),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: NumberField(label: strings.t('library.product.k'), controller: _kController, hint: '0'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Row(
                    children: [
                      Expanded(
                        child: NumberField(
                          label: strings.t('library.product.bag'),
                          controller: _bagController,
                          suffix: 'kg',
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: NumberField(
                          label: strings.t('library.product.price'),
                          controller: _priceController,
                          hint: '0',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  LabeledField(
                    label: strings.t('library.product.currency'),
                    child: Wrap(
                      spacing: AppSpace.sm,
                      children: [
                        for (final currency in Currency.values)
                          ChoiceChip(
                            label: Text(UnitLabels.currencySymbol[currency]!),
                            selected: _currency == currency,
                            onSelected: (_) => setState(() => _currency = currency),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  LabeledField(
                    label: strings.t('library.product.availability'),
                    child: Wrap(
                      spacing: AppSpace.sm,
                      children: [
                        for (final availability in Availability.values)
                          ChoiceChip(
                            label: Text(UnitLabels.availability[availability]!),
                            selected: _availability == availability,
                            onSelected: (_) => setState(() => _availability = availability),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  LabeledField(
                    label: strings.t('library.product.pricing'),
                    child: Wrap(
                      spacing: AppSpace.sm,
                      children: [
                        for (final pricing in Provenance.values)
                          ChoiceChip(
                            label: Text(UnitLabels.provenance[pricing]!),
                            selected: _pricing == pricing,
                            onSelected: (_) => setState(() => _pricing = pricing),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  LabeledField(
                    label: strings.t('library.product.supplier'),
                    hint: strings.t('common.optional'),
                    child: TextFormField(
                      controller: _supplierController,
                      style: AppInputs.text,
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.t('library.product.selected')),
                    value: _selected,
                    onChanged: (value) => setState(() => _selected = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.t('library.product.disabled')),
                    subtitle: Text(strings.t('library.product.disabled.note')),
                    value: _disabled,
                    onChanged: (value) => setState(() => _disabled = value),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  LabeledField(
                    label: strings.t('library.product.notes'),
                    hint: strings.t('common.optional'),
                    child: TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      style: AppInputs.text,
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
      ),
    );
  }
}
