import '../models/models.dart';

class CalculationInput {
  const CalculationInput({
    required this.areaHectares,
    required this.targetsPerHectare,
    required this.products,
  });

  final double areaHectares;
  final NutrientTarget targetsPerHectare;
  final List<FertiliserProduct> products;
}

class CalculationResult {
  const CalculationResult({
    required this.success,
    required this.lines,
    required this.balances,
    required this.warnings,
    required this.notes,
    this.failureCode,
  });

  final bool success;
  final List<ProductLine> lines;
  final List<NutrientBalance> balances;
  final List<String> warnings;
  final List<String> notes;
  final String? failureCode;

  Map<Currency, double> get costByCurrency {
    final totals = <Currency, double>{};
    for (final line in lines) {
      totals[line.currency] = (totals[line.currency] ?? 0) + line.cost;
    }
    return totals;
  }

  double get totalCost =>
      costByCurrency.values.fold(0, (sum, value) => sum + value);

  bool get hasMixedCurrencies => costByCurrency.length > 1;

  int get totalBags => lines.fold(0, (sum, line) => sum + line.bagsToBuy);

  double get totalRequiredKg =>
      lines.fold(0, (sum, line) => sum + line.quantityRequiredKg);

  double get totalPurchasedKg =>
      lines.fold(0, (sum, line) => sum + line.quantityPurchasedKg);

  double coverageScore(NutrientKind kind) {
    final balance = balanceOf(kind);
    if (balance == null || balance.targetKg <= 0) return 1;
    return balance.suppliedKg / balance.targetKg;
  }

  NutrientBalance? balanceOf(NutrientKind kind) {
    for (final balance in balances) {
      if (balance.kind == kind) return balance;
    }
    return null;
  }

  Currency get dominantCurrency {
    final totals = costByCurrency;
    if (totals.isEmpty) return Currency.rwf;
    final entry = totals.entries.reduce((a, b) => b.value > a.value ? b : a);
    return entry.key;
  }
}

class _LineDraft {
  _LineDraft(this.product);

  final FertiliserProduct product;
  double quantityRequiredKg = 0;
  final Map<NutrientKind, double> supplied = {
    NutrientKind.nitrogen: 0,
    NutrientKind.phosphate: 0,
    NutrientKind.potash: 0,
  };
}

class CalculationEngine {
  static const List<String> methodDescription = [
    'Step 1: convert plot area to hectares and multiply each kg/ha nutrient target by the area to obtain the nutrient needs of the plot in kilograms.',
    'Step 2: cover the most constrained nutrient first by choosing the available product that delivers that nutrient at the lowest recorded cost per kilogram of nutrient (or the highest nutrient share when prices are missing).',
    'Step 3: record every nutrient each selected product contributes, so nitrogen supplied by blends such as DAP is never counted twice.',
    'Step 4: cover any remaining nitrogen with the best remaining nitrogen product and re-check the three nutrient balances.',
    'Step 5: round bag counts up to whole bags, keeping the exact required quantity and the purchased excess separate.',
  ];

  static CalculationResult solve({
    required CalculationInput input,
    Map<NutrientKind, String> forcedProductByNutrient = const {},
  }) {
    if (input.areaHectares <= 0 || !input.areaHectares.isFinite) {
      return const CalculationResult(
        success: false,
        lines: [],
        balances: [],
        warnings: [],
        notes: [],
        failureCode: 'invalidArea',
      );
    }

    final warnings = <String>[];
    final notes = <String>[];
    final usable = <FertiliserProduct>[];
    for (final product in input.products) {
      if (product.disabled) {
        warnings.add(
          '${product.name} is disabled in your library and was not used.',
        );
        continue;
      }
      if (!product.compositionValid) {
        warnings.add(
          '${product.name} has an invalid nutrient composition and was not used.',
        );
        continue;
      }
      if (product.availability == Availability.unavailable) {
        warnings.add('${product.name} is marked unavailable and was not used.');
        continue;
      }
      usable.add(product);
    }

    if (usable.isEmpty) {
      return CalculationResult(
        success: false,
        lines: const [],
        balances: const [],
        warnings: warnings,
        notes: notes,
        failureCode: 'noProducts',
      );
    }

    final needs = <NutrientKind, double>{};
    final supplied = <NutrientKind, double>{};
    for (final kind in NutrientKind.values) {
      needs[kind] = input.targetsPerHectare.of(kind) * input.areaHectares;
      supplied[kind] = 0;
    }

    final drafts = <String, _LineDraft>{};
    final coveredBy = <NutrientKind, List<String>>{
      NutrientKind.nitrogen: [],
      NutrientKind.phosphate: [],
      NutrientKind.potash: [],
    };

    final order = NutrientKind.values.toList()
      ..sort((a, b) {
        final countA = usable.where((p) => p.fractionOf(a) > 0).length;
        final countB = usable.where((p) => p.fractionOf(b) > 0).length;
        if (countA != countB) return countA.compareTo(countB);
        return NutrientKind.values
            .indexOf(a)
            .compareTo(NutrientKind.values.indexOf(b));
      });

    for (final kind in order) {
      final needed = needs[kind]! - supplied[kind]!;
      if (needed <= 1e-9) continue;

      final forcedId = forcedProductByNutrient[kind];
      final eligible = usable.where((product) {
        if (product.fractionOf(kind) <= 0) return false;
        if (forcedId != null) return product.id == forcedId;
        return true;
      }).toList();

      if (eligible.isEmpty) {
        warnings.add(
          'None of the selected products contain ${UnitLabels.nutrientLong[kind]}. '
          'Add a product that supplies it, or review the target with an extension officer.',
        );
        continue;
      }

      bool keepsTargets(FertiliserProduct product, double quantity) {
        for (final other in NutrientKind.values) {
          final contribution = quantity * product.fractionOf(other);
          if (contribution <= 1e-9) continue;
          final otherTarget = needs[other]!;
          if (otherTarget <= 1e-9) return false;
          if (supplied[other]! + contribution > otherTarget * 1.25 + 1e-9) {
            return false;
          }
        }
        return true;
      }

      var candidates = eligible
          .where(
            (product) =>
                keepsTargets(product, needed / product.fractionOf(kind)),
          )
          .toList();
      if (candidates.isEmpty) {
        candidates = eligible;
        notes.add(
          'Only products that also carry other nutrients could cover '
          '${UnitLabels.nutrientLong[kind]}, so the plan oversupplies at least one nutrient.',
        );
      }

      final priced = candidates.where((p) => p.hasPrice).toList();
      final comparablePricing =
          priced.length == candidates.length && priced.isNotEmpty;

      candidates.sort((a, b) {
        if (comparablePricing) {
          final costA = a.pricePerKgCostPerNutrient(kind);
          final costB = b.pricePerKgCostPerNutrient(kind);
          if ((costA - costB).abs() > 1e-9) return costA.compareTo(costB);
        }
        final fractionCompare = b
            .fractionOf(kind)
            .compareTo(a.fractionOf(kind));
        if (fractionCompare != 0) return fractionCompare;
        return a.name.compareTo(b.name);
      });

      final chosen = candidates.first;
      final fraction = chosen.fractionOf(kind);
      final quantity = needed / fraction;

      final draft = drafts.putIfAbsent(chosen.id, () => _LineDraft(chosen));
      draft.quantityRequiredKg += quantity;
      draft.supplied[kind] = draft.supplied[kind]! + needed;
      if (!coveredBy[kind]!.contains(chosen.name)) {
        coveredBy[kind]!.add(chosen.name);
      }
      supplied[kind] = needs[kind]!;

      for (final other in NutrientKind.values) {
        if (other == kind) continue;
        final contribution = quantity * chosen.fractionOf(other);
        if (contribution <= 0) continue;
        draft.supplied[other] = draft.supplied[other]! + contribution;
        supplied[other] = supplied[other]! + contribution;
        if (!coveredBy[other]!.contains(chosen.name)) {
          coveredBy[other]!.add(chosen.name);
        }
      }
    }

    final lines = drafts.values.map((draft) {
      final product = draft.product;
      final bags = draft.quantityRequiredKg <= 0
          ? 0
          : (draft.quantityRequiredKg / product.bagSizeKg).ceil();
      final cost = product.hasPrice ? bags * product.pricePerBag : 0.0;
      final looseCost = product.hasPrice
          ? draft.quantityRequiredKg * product.pricePerKg
          : 0.0;
      if (!product.hasPrice) {
        warnings.add(
          '${product.name} has no recorded bag price, so its cost is not included.',
        );
      }
      if (product.pricing == Provenance.demonstration && product.hasPrice) {
        notes.add(
          'The price used for ${product.name} is demonstration data, not a verified market price.',
        );
      }
      return ProductLine(
        productId: product.id,
        name: product.name,
        label: product.label,
        type: product.type,
        nPercent: product.nPercent,
        p2o5Percent: product.p2o5Percent,
        k2oPercent: product.k2oPercent,
        bagSizeKg: product.bagSizeKg,
        pricePerBag: product.pricePerBag,
        currency: product.currency,
        supplier: product.supplier,
        quantityRequiredKg: draft.quantityRequiredKg,
        bagsToBuy: bags,
        cost: cost,
        looseCost: looseCost,
        nutrientsSupplied: Map.of(draft.supplied),
        pricing: product.pricing,
      );
    }).toList()..sort((a, b) => b.quantityRequiredKg.compareTo(a.quantityRequiredKg));

    final balances = NutrientKind.values.map((kind) {
      final deficit = needs[kind]! - supplied[kind]!;
      if (deficit > 1e-6) {
        warnings.add(
          'The selected products do not cover the ${UnitLabels.nutrientLong[kind]} target. '
          'The plan is short by ${deficit.toStringAsFixed(2)} kg.',
        );
      }
      final oversupply = supplied[kind]! - needs[kind]!;
      if (oversupply > 1e-6) {
        notes.add(
          'The plan supplies ${oversupply.toStringAsFixed(2)} kg more ${UnitLabels.nutrientLong[kind]} '
          'than the target because blended products contribute several nutrients at once.',
        );
      }
      return NutrientBalance(
        kind: kind,
        targetKg: needs[kind]!,
        suppliedKg: supplied[kind]!,
        coveredByProducts: List.of(coveredBy[kind]!),
      );
    }).toList();

    if (lines.map((line) => line.currency).toSet().length > 1) {
      warnings.add(
        'Your products use different currencies, so the total cost cannot be added into a single amount. '
        'Each product cost is shown in its own currency.',
      );
    }

    if (lines.isEmpty) {
      return CalculationResult(
        success: false,
        lines: const [],
        balances: const [],
        warnings: warnings,
        notes: notes,
        failureCode: 'noCoverage',
      );
    }

    return CalculationResult(
      success: true,
      lines: lines,
      balances: balances,
      warnings: warnings.toSet().toList(),
      notes: notes.toSet().toList(),
    );
  }

  static List<CalculationResult> solveVariants({
    required CalculationInput input,
    int maxVariants = 4,
  }) {
    final usable = input.products
        .where(
          (p) =>
              !p.disabled &&
              p.compositionValid &&
              p.availability != Availability.unavailable,
        )
        .toList();
    if (usable.isEmpty) return const [];

    NutrientKind anchor = NutrientKind.phosphate;
    var anchorCount = usable.where((p) => p.fractionOf(anchor) > 0).length;
    for (final kind in NutrientKind.values) {
      final count = usable.where((p) => p.fractionOf(kind) > 0).length;
      if (count > 0 && (anchorCount == 0 || count < anchorCount)) {
        anchor = kind;
        anchorCount = count;
      }
    }

    final anchorProducts =
        usable.where((p) => p.fractionOf(anchor) > 0).toList()..sort((a, b) {
          if (a.hasPrice && b.hasPrice) {
            final compare = a
                .pricePerKgCostPerNutrient(anchor)
                .compareTo(b.pricePerKgCostPerNutrient(anchor));
            if (compare != 0) return compare;
          }
          return b.fractionOf(anchor).compareTo(a.fractionOf(anchor));
        });

    final results = <CalculationResult>[];
    final seenKeys = <String>{};
    for (final product in anchorProducts.take(maxVariants)) {
      final result = solve(
        input: input,
        forcedProductByNutrient: {anchor: product.id},
      );
      if (!result.success) continue;
      final key = result.lines.map((l) => l.productId).toList()..sort();
      if (seenKeys.add(key.join('|'))) results.add(result);
    }

    results.sort((a, b) {
      final missingA = a.lines.any((line) => !line.hasPrice);
      final missingB = b.lines.any((line) => !line.hasPrice);
      if (missingA != missingB) return missingA ? 1 : -1;
      if (a.hasMixedCurrencies != b.hasMixedCurrencies) {
        return a.hasMixedCurrencies ? 1 : -1;
      }
      return a.totalCost.compareTo(b.totalCost);
    });
    return results;
  }
}

extension on FertiliserProduct {
  double pricePerKgCostPerNutrient(NutrientKind kind) {
    final fraction = fractionOf(kind);
    if (fraction <= 0) return double.infinity;
    return pricePerKg / fraction;
  }
}
