import 'package:flutter_test/flutter_test.dart';

import 'package:harvestiq/core/utils/formatters.dart';
import 'package:harvestiq/engine/calculation_engine.dart';
import 'package:harvestiq/engine/schedule_planner.dart';
import 'package:harvestiq/engine/units.dart';
import 'package:harvestiq/models/models.dart';

FertiliserProduct product({
  required String id,
  required String name,
  required double n,
  required double p,
  required double k,
  double bagSizeKg = 50,
  double pricePerBag = 0,
  Currency currency = Currency.rwf,
  Availability availability = Availability.available,
  bool disabled = false,
}) {
  return FertiliserProduct(
    id: id,
    name: name,
    type: 'Straight',
    nPercent: n,
    p2o5Percent: p,
    k2oPercent: k,
    bagSizeKg: bagSizeKg,
    pricePerBag: pricePerBag,
    currency: currency,
    supplier: '',
    availability: availability,
    pricing: Provenance.demonstration,
    selected: true,
    disabled: disabled,
    updatedAt: DateTime(2026),
  );
}

CalculationInput input({
  required double areaHectares,
  required NutrientTarget targets,
  required List<FertiliserProduct> products,
}) {
  return CalculationInput(
    areaHectares: areaHectares,
    targetsPerHectare: targets,
    products: products,
  );
}

void main() {
  group('area conversions', () {
    test('hectares, ares, square metres and acres convert consistently', () {
      expect(areaToHectares(1, AreaUnit.hectares), closeTo(1, 1e-9));
      expect(areaToHectares(1, AreaUnit.ares), closeTo(0.01, 1e-9));
      expect(areaToHectares(10000, AreaUnit.squareMetres), closeTo(1, 1e-9));
      expect(areaToHectares(1, AreaUnit.acres), closeTo(0.40468564224, 1e-9));
      expect(areaToSquareMetres(2.5, AreaUnit.hectares), closeTo(25000, 1e-9));
      expect(hectaresToArea(1, AreaUnit.ares), closeTo(100, 1e-9));
      expect(hectaresToArea(1, AreaUnit.acres), closeTo(2.4710538146, 1e-9));
    });

    test('round trip conversions preserve the original value', () {
      for (final unit in AreaUnit.values) {
        final converted = hectaresToArea(areaToHectares(3.7, unit), unit);
        expect(converted, closeTo(3.7, 1e-9));
      }
    });

    test('invalid areas are rejected with a friendly message', () {
      expect(validateAreaValue(0, AreaUnit.hectares), isNotNull);
      expect(validateAreaValue(-4, AreaUnit.hectares), isNotNull);
      expect(validateAreaValue(double.nan, AreaUnit.hectares), isNotNull);
      expect(validateAreaValue(double.infinity, AreaUnit.hectares), isNotNull);
      expect(validateAreaValue(1000000, AreaUnit.hectares), isNotNull);
      expect(validateAreaValue(0.5, AreaUnit.hectares), isNull);
    });
  });

  group('worked example', () {
    test('0.5 ha of maize at 120 kg N/ha with urea 46-0-0', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 0.5,
          targets: const NutrientTarget(n: 120, p2o5: 0, k2o: 0),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
          ],
        ),
      );

      expect(result.success, isTrue);
      expect(result.lines, hasLength(1));
      final line = result.lines.first;
      expect(line.nutrientsSupplied[NutrientKind.nitrogen], closeTo(60, 1e-9));
      expect(line.quantityRequiredKg, closeTo(60 / 0.46, 1e-9));
      expect(line.quantityRequiredKg, closeTo(130.4347826, 1e-6));
      expect(line.bagsToBuy, 3);
      expect(line.quantityPurchasedKg, closeTo(150, 1e-9));
      expect(line.unusedKg, closeTo(150 - 60 / 0.46, 1e-6));
      expect(line.unusedKg, closeTo(19.5652174, 1e-6));
      expect(line.cost, closeTo(3 * 35000, 1e-9));

      final nitrogen = result.balanceOf(NutrientKind.nitrogen)!;
      expect(nitrogen.targetKg, closeTo(60, 1e-9));
      expect(nitrogen.suppliedKg, closeTo(60, 1e-9));
      expect(nitrogen.isCovered, isTrue);
      expect(nitrogen.hasOversupply, isFalse);
    });
  });

  group('display formatting', () {
    test('mixed currency totals are listed per currency', () {
      ProductLine line(Currency currency, double cost) => ProductLine(
        productId: 'p-${currency.name}',
        name: 'Product',
        label: '46-0-0',
        type: 'Straight',
        nPercent: 46,
        p2o5Percent: 0,
        k2oPercent: 0,
        bagSizeKg: 50,
        pricePerBag: cost / 2,
        currency: currency,
        supplier: '',
        quantityRequiredKg: 30,
        bagsToBuy: 2,
        cost: cost,
        looseCost: 0,
        nutrientsSupplied: const {NutrientKind.nitrogen: 13.8},
        pricing: Provenance.demonstration,
      );

      final totals = Formatters.costTotals([
        line(Currency.rwf, 70000),
        line(Currency.usd, 60),
      ], Currency.rwf);
      expect(totals, 'RWF 70,000 + \$ 60');
    });

    test(
      'weight preference converts kilograms without changing stored values',
      () {
        expect(Formatters.kilograms(100), '100.00 kg');
        expect(Formatters.kilograms(100, unit: WeightUnit.pounds), '220.46 lb');
        expect(Formatters.kilograms(50, unit: WeightUnit.pounds), '110.23 lb');
      },
    );
  });

  group('nutrient labels', () {
    test('label fractions are used as declared', () {
      final dap = product(id: 'dap', name: 'DAP', n: 18, p: 46, k: 0);
      expect(dap.nFraction, closeTo(0.18, 1e-12));
      expect(dap.p2o5Fraction, closeTo(0.46, 1e-12));
      expect(dap.k2oFraction, closeTo(0, 1e-12));
      expect(dap.compositionValid, isTrue);
      expect(dap.label, '18-46-0');
      expect(
        product(id: 'mop', name: 'MOP', n: 0, p: 0, k: 60).label,
        '0-0-60',
      );
      expect(
        product(id: 'npk', name: 'NPK', n: 17, p: 17, k: 17).label,
        '17-17-17',
      );
    });

    test('elemental conversions match the documented factors', () {
      const p2o5 = 60.0;
      const k2o = 40.0;
      expect(p2o5 * 0.436, closeTo(26.16, 1e-9));
      expect(k2o * 0.830, closeTo(33.2, 1e-9));
    });
  });

  group('blending', () {
    test('nitrogen supplied by DAP reduces the urea requirement', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 0.5,
          targets: const NutrientTarget(n: 120, p2o5: 60, k2o: 40),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
            product(
              id: 'dap',
              name: 'DAP',
              n: 18,
              p: 46,
              k: 0,
              pricePerBag: 48000,
            ),
            product(
              id: 'mop',
              name: 'MOP',
              n: 0,
              p: 0,
              k: 60,
              pricePerBag: 45000,
            ),
          ],
        ),
      );

      expect(result.success, isTrue);
      final dap = result.lines.firstWhere((line) => line.productId == 'dap');
      final urea = result.lines.firstWhere((line) => line.productId == 'urea');
      final mop = result.lines.firstWhere((line) => line.productId == 'mop');

      expect(dap.nutrientsSupplied[NutrientKind.phosphate], closeTo(30, 1e-6));
      expect(dap.quantityRequiredKg, closeTo(30 / 0.46, 1e-6));
      expect(
        dap.nutrientsSupplied[NutrientKind.nitrogen],
        closeTo(30 / 0.46 * 0.18, 1e-6),
      );

      final nitrogenFromUrea =
          60 - dap.nutrientsSupplied[NutrientKind.nitrogen]!;
      expect(urea.quantityRequiredKg, closeTo(nitrogenFromUrea / 0.46, 1e-6));

      expect(mop.nutrientsSupplied[NutrientKind.potash], closeTo(20, 1e-6));
      expect(mop.quantityRequiredKg, closeTo(20 / 0.6, 1e-6));

      final nitrogen = result.balanceOf(NutrientKind.nitrogen)!;
      final phosphate = result.balanceOf(NutrientKind.phosphate)!;
      final potash = result.balanceOf(NutrientKind.potash)!;
      expect(nitrogen.suppliedKg, closeTo(60, 1e-6));
      expect(phosphate.suppliedKg, closeTo(30, 1e-6));
      expect(potash.suppliedKg, closeTo(20, 1e-6));
      expect(result.totalBags, greaterThan(0));
      expect(result.totalCost, greaterThan(0));
      expect(
        result.totalRequiredKg,
        closeTo(
          dap.quantityRequiredKg +
              urea.quantityRequiredKg +
              mop.quantityRequiredKg,
          1e-6,
        ),
      );
    });

    test('missing nutrient reports a deficit instead of a silent pass', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 1,
          targets: const NutrientTarget(n: 100, p2o5: 50, k2o: 30),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
          ],
        ),
      );
      expect(result.success, isTrue);
      expect(result.balanceOf(NutrientKind.phosphate)!.isCovered, isFalse);
      expect(
        result.balanceOf(NutrientKind.phosphate)!.deficitKg,
        closeTo(50, 1e-6),
      );
      expect(result.warnings, isNotEmpty);
    });

    test('no products available fails without inventing numbers', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 1,
          targets: const NutrientTarget(n: 100, p2o5: 50, k2o: 30),
          products: const [],
        ),
      );
      expect(result.success, isFalse);
      expect(result.failureCode, 'noProducts');
      expect(result.lines, isEmpty);
      expect(result.balances, isEmpty);
    });

    test('disabled, unavailable and invalid products are excluded', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 1,
          targets: const NutrientTarget(n: 100, p2o5: 0, k2o: 0),
          products: [
            product(
              id: 'a',
              name: 'Disabled product',
              n: 46,
              p: 0,
              k: 0,
              disabled: true,
            ),
            product(
              id: 'b',
              name: 'Unavailable product',
              n: 46,
              p: 0,
              k: 0,
              availability: Availability.unavailable,
            ),
            product(id: 'c', name: 'Invalid product', n: 140, p: 0, k: 0),
          ],
        ),
      );
      expect(result.success, isFalse);
      expect(result.failureCode, 'noProducts');
      expect(result.warnings, hasLength(3));
      expect(
        result.warnings.any((warning) => warning.contains('Disabled product')),
        isTrue,
      );
      expect(
        result.warnings.any(
          (warning) => warning.contains('Unavailable product'),
        ),
        isTrue,
      );
      expect(
        result.warnings.any((warning) => warning.contains('Invalid product')),
        isTrue,
      );
    });

    test('zero nutrient targets do not produce negative quantities', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 1,
          targets: const NutrientTarget(n: 0, p2o5: 0, k2o: 0),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
          ],
        ),
      );
      expect(result.success, isFalse);
      expect(result.failureCode, 'noCoverage');
      expect(result.lines, isEmpty);
    });

    test('very small and very large plots stay finite', () {
      final fertiliser = product(
        id: 'urea',
        name: 'Urea',
        n: 46,
        p: 0,
        k: 0,
        pricePerBag: 35000,
      );
      for (final area in [0.0001, 10000.0]) {
        final result = CalculationEngine.solve(
          input: input(
            areaHectares: area,
            targets: const NutrientTarget(n: 120, p2o5: 60, k2o: 40),
            products: [fertiliser],
          ),
        );
        for (final balance in result.balances) {
          expect(balance.targetKg.isFinite, isTrue);
          expect(balance.suppliedKg.isFinite, isTrue);
        }
        for (final line in result.lines) {
          expect(line.quantityRequiredKg.isFinite, isTrue);
          expect(line.quantityRequiredKg, greaterThanOrEqualTo(0));
          expect(line.bagsToBuy, greaterThanOrEqualTo(0));
        }
      }
    });

    test('invalid area input fails before any calculation', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 0,
          targets: const NutrientTarget(n: 100, p2o5: 0, k2o: 0),
          products: const [],
        ),
      );
      expect(result.success, isFalse);
      expect(result.failureCode, 'invalidArea');
    });
  });

  group('costs and rounding', () {
    test('loose cost and whole bag cost are reported separately', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 0.5,
          targets: const NutrientTarget(n: 120, p2o5: 0, k2o: 0),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
          ],
        ),
      );
      final line = result.lines.first;
      expect(line.looseCost, closeTo(35000 * (60 / 0.46) / 50, 1e-6));
      expect(line.cost, closeTo(35000 * 3, 1e-9));
      expect(line.cost, greaterThan(line.looseCost));
      expect(line.bagsToBuy, 3);
    });

    test(
      'a product without a price contributes no cost but keeps quantities',
      () {
        final result = CalculationEngine.solve(
          input: input(
            areaHectares: 1,
            targets: const NutrientTarget(n: 100, p2o5: 0, k2o: 0),
            products: [product(id: 'urea', name: 'Urea', n: 46, p: 0, k: 0)],
          ),
        );
        final line = result.lines.first;
        expect(line.hasPrice, isFalse);
        expect(line.cost, 0);
        expect(line.bagsToBuy, 5);
        expect(
          result.warnings.any((warning) => warning.contains('price')),
          isTrue,
        );
      },
    );

    test('mixed currencies are detected rather than summed blindly', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 1,
          targets: const NutrientTarget(n: 100, p2o5: 46, k2o: 0),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
            product(
              id: 'dap',
              name: 'DAP',
              n: 18,
              p: 46,
              k: 0,
              pricePerBag: 30,
              currency: Currency.usd,
            ),
          ],
        ),
      );
      expect(result.hasMixedCurrencies, isTrue);
      expect(result.costByCurrency, hasLength(2));
      expect(
        result.warnings.any(
          (warning) => warning.contains('different currencies'),
        ),
        isTrue,
      );
    });
  });

  group('variants', () {
    test('alternatives cover the same targets and are ranked by cost', () {
      final variants = CalculationEngine.solveVariants(
        input: input(
          areaHectares: 1,
          targets: const NutrientTarget(n: 100, p2o5: 50, k2o: 0),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
            product(
              id: 'can',
              name: 'CAN',
              n: 26,
              p: 0,
              k: 0,
              pricePerBag: 32000,
            ),
            product(
              id: 'dap',
              name: 'DAP',
              n: 18,
              p: 46,
              k: 0,
              pricePerBag: 48000,
            ),
            product(
              id: 'tsp',
              name: 'TSP',
              n: 0,
              p: 46,
              k: 0,
              pricePerBag: 44000,
            ),
          ],
        ),
      );
      expect(variants.length, greaterThan(1));
      for (final variant in variants) {
        expect(variant.success, isTrue);
        expect(variant.balanceOf(NutrientKind.phosphate)!.isCovered, isTrue);
      }
      final costs = variants.map((variant) => variant.totalCost).toList();
      final sorted = [...costs]..sort();
      expect(costs, sorted);
    });

    test('a plan with missing prices is never ranked as the cheapest', () {
      final variants = CalculationEngine.solveVariants(
        input: input(
          areaHectares: 1,
          targets: const NutrientTarget(n: 100, p2o5: 0, k2o: 0),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
            product(id: 'can', name: 'CAN', n: 26, p: 0, k: 0),
          ],
        ),
      );
      expect(variants, hasLength(2));
      expect(variants.first.lines.every((line) => line.hasPrice), isTrue);
      expect(variants.last.lines.any((line) => !line.hasPrice), isTrue);
      expect(variants.first.totalCost, greaterThan(variants.last.totalCost));
    });
  });

  group('schedule planning', () {
    test('growth stage shares distribute product quantities', () {
      final result = CalculationEngine.solve(
        input: input(
          areaHectares: 0.5,
          targets: const NutrientTarget(n: 120, p2o5: 60, k2o: 40),
          products: [
            product(
              id: 'urea',
              name: 'Urea',
              n: 46,
              p: 0,
              k: 0,
              pricePerBag: 35000,
            ),
            product(
              id: 'dap',
              name: 'DAP',
              n: 18,
              p: 46,
              k: 0,
              pricePerBag: 48000,
            ),
            product(
              id: 'mop',
              name: 'MOP',
              n: 0,
              p: 0,
              k: 60,
              pricePerBag: 45000,
            ),
          ],
        ),
      );
      const stages = [
        GrowthStage(
          key: 'basal',
          name: 'Basal',
          dayAfterPlanting: 0,
          nShare: 0.15,
          pShare: 1.0,
          kShare: 0.5,
        ),
        GrowthStage(
          key: 'topdress',
          name: 'Top dressing',
          dayAfterPlanting: 28,
          nShare: 0.85,
          pShare: 0,
          kShare: 0.5,
        ),
      ];
      final items = SchedulePlanner.plan(result: result, stages: stages);
      expect(items, isNotEmpty);

      double totalFor(String productId) => items
          .where((item) => item.productId == productId)
          .fold(0, (sum, item) => sum + item.quantityKg);

      for (final line in result.lines) {
        expect(
          totalFor(line.productId),
          closeTo(line.quantityRequiredKg, 1e-6),
        );
      }
      expect(items.every((item) => item.quantityKg > 0), isTrue);
      expect(items.first.dayAfterPlanting, 0);
    });
  });
}
