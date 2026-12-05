import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:harvestiq/app.dart';
import 'package:harvestiq/data/app_state.dart';
import 'package:harvestiq/engine/calculation_engine.dart';
import 'package:harvestiq/engine/explanation_engine.dart';
import 'package:harvestiq/models/models.dart';
import 'package:harvestiq/data/seed_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('application launches and shows the HARVESTIQ splash', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();

    await tester.pumpWidget(HarvestIqApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('HARVESTIQ'), findsWidgets);
    expect(find.text('Grow smarter. Feed your soil. Harvest more.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('seed data builds a consistent demonstration farm', () {
    final crops = SeedData.crops();
    final products = SeedData.products();
    final plots = SeedData.plots();
    final bundle = SeedData.demoRecords(crops: crops, products: products, plots: plots);

    expect(crops, hasLength(greaterThanOrEqualTo(5)));
    expect(products, hasLength(greaterThanOrEqualTo(4)));
    expect(plots, hasLength(3));
    expect(bundle.calculations, hasLength(1));
    expect(bundle.scheduleEntries, isNotEmpty);
    expect(bundle.applications, isNotEmpty);
    expect(bundle.seasons, hasLength(2));

    final calculation = bundle.calculations.first;
    expect(calculation.lines, isNotEmpty);
    expect(calculation.totalBags, greaterThan(0));
    expect(calculation.explanation, isNotEmpty);
    expect(calculation.areaHectares, closeTo(0.5, 1e-9));
    expect(
      bundle.scheduleEntries.every((entry) => entry.quantityKg > 0),
      isTrue,
    );
  });

  test('explanation engine uses the real calculation values', () {
    final crop = SeedData.crops().first;
    final result = CalculationResult(
      success: true,
      lines: [
        ProductLine(
          productId: 'urea',
          name: 'Urea',
          label: '46-0-0',
          type: 'Straight nitrogen',
          nPercent: 46,
          p2o5Percent: 0,
          k2oPercent: 0,
          bagSizeKg: 50,
          pricePerBag: 35000,
          currency: Currency.rwf,
          supplier: '',
          quantityRequiredKg: 130.4347826,
          bagsToBuy: 3,
          cost: 105000,
          looseCost: 99674,
          nutrientsSupplied: const {
            NutrientKind.nitrogen: 60,
            NutrientKind.phosphate: 0,
            NutrientKind.potash: 0,
          },
          pricing: Provenance.demonstration,
        ),
      ],
      balances: const [
        NutrientBalance(
          kind: NutrientKind.nitrogen,
          targetKg: 60,
          suppliedKg: 60,
          coveredByProducts: ['Urea'],
        ),
      ],
      warnings: const [],
      notes: const [],
    );

    final paragraphs = ExplanationEngine.paragraphs(
      plotName: 'Test plot',
      areaHectares: 0.5,
      cropName: crop.name,
      targetsPerHectare: crop.target,
      result: result,
      currency: Currency.rwf,
    );

    expect(paragraphs.join(' '), contains('130.43'));
    expect(paragraphs.join(' '), contains('5000 square metres'));
    expect(paragraphs, isNotEmpty);
  });
}
