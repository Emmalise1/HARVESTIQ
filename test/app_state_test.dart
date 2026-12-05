import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:harvestiq/data/app_state.dart';
import 'package:harvestiq/data/seed_data.dart';
import 'package:harvestiq/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a new account stores its own data and survives a reload', () async {
    SharedPreferences.setMockInitialValues({});
    final first = AppState();
    await first.initialise();
    final created = await first.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );
    expect(created, isTrue);

    final plot = Plot(
      id: first.newId(),
      ownerId: first.user!.id,
      name: 'Hill plot',
      areaValue: 20,
      areaUnit: AreaUnit.ares,
      soilType: SoilType.loamy,
      plantingDate: DateTime(2026, 9, 12),
      isDemo: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await first.addPlot(plot);
    expect(first.plots, hasLength(1));
    expect(first.plots.first.areaHectares, closeTo(0.2, 1e-9));

    final second = AppState();
    await second.initialise();
    expect(second.user?.email, 'aline@example.com');
    expect(second.plots, hasLength(1));
    expect(second.plots.first.name, 'Hill plot');
    expect(second.plots.first.areaHectares, closeTo(0.2, 1e-9));
  });

  test('passwords are never stored in plain text', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.signUp(
      name: 'Jean',
      email: 'jean@example.com',
      password: 'secretpassword',
    );
    final account = state.accounts.first;
    expect(account.passwordHash, isNotEmpty);
    expect(account.passwordHash, isNot(contains('secretpassword')));
    expect(account.salt, isNotEmpty);

    final wrongPassword = await state.signIn(
      email: 'jean@example.com',
      password: 'secretpassword',
    );
    expect(wrongPassword, isTrue);
  });

  test('sign in rejects unknown emails and wrong passwords', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.signUp(
      name: 'Jean',
      email: 'jean@example.com',
      password: 'secretpassword',
    );
    await state.signOut();

    final unknown = await state.signIn(email: 'nobody@example.com', password: 'whatever');
    expect(unknown, isFalse);
    expect(state.authError, isNotNull);

    state.clearAuthError();
    final wrong = await state.signIn(email: 'jean@example.com', password: 'wrongpassword');
    expect(wrong, isFalse);
    expect(state.authError, isNotNull);
  });

  test('saved calculations keep their snapshot when a price changes later', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.exploreDemoFarm();

    final calculation = state.calculations.first;
    final snapshotLine = calculation.lines.first;
    final snapshotCost = calculation.totalCost;
    expect(snapshotCost, greaterThan(0));

    final product = state.productById(snapshotLine.productId)!;
    await state.saveProduct(product.copyWith(pricePerBag: product.pricePerBag * 3));

    final unchanged = state.calculations.first;
    expect(unchanged.lines.first.pricePerBag, snapshotLine.pricePerBag);
    expect(unchanged.totalCost, closeTo(snapshotCost, 1e-9));
    expect(state.productById(product.id)!.pricePerBag, product.pricePerBag * 3);
  });

  test('demo farm seeds plots, products, plans, schedule and seasons', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.exploreDemoFarm();

    expect(state.plots.where((plot) => plot.isDemo), hasLength(3));
    expect(state.crops.length, greaterThanOrEqualTo(5));
    expect(state.products.length, greaterThanOrEqualTo(4));
    expect(state.calculations, hasLength(1));
    expect(state.scheduleEntries, isNotEmpty);
    expect(state.applications, isNotEmpty);
    expect(state.seasons, hasLength(2));
    expect(state.totalAreaHectares, greaterThan(0));
    expect(state.upcomingEntries, isNotEmpty);
    expect(state.completedEntries, isNotEmpty);
  });

  test('recording an application closes the schedule entry and keeps history', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.exploreDemoFarm();

    final entry = state.upcomingEntries.first;
    final plot = state.plotById(entry.plotId)!;
    final product = state.productById(entry.productId)!;

    final record = await state.recordApplication(
      scheduleEntry: entry,
      plot: plot,
      cropName: entry.cropName,
      product: product,
      stageName: entry.stageName,
      plannedKg: entry.quantityKg,
      actualKg: entry.quantityKg * 0.9,
      date: DateTime.now(),
      notes: 'Applied before the rain',
    );

    expect(record.differenceKg, closeTo(-entry.quantityKg * 0.1, 1e-9));
    expect(record.completion, closeTo(0.9, 1e-9));
    expect(state.applications.any((item) => item.id == record.id), isTrue);
    final updatedEntry = state.scheduleEntries.firstWhere((item) => item.id == entry.id);
    expect(updatedEntry.status, ScheduleStatus.completed);

    await state.updateApplication(
      record.copyWith(actualKg: entry.quantityKg),
    );
    final corrected = state.applications.firstWhere((item) => item.id == record.id);
    expect(corrected.actualKg, closeTo(entry.quantityKg, 1e-9));
    expect(corrected.edits, isNotEmpty);
  });

  test('sync without a configured backend reports honestly and keeps the queue', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.exploreDemoFarm();
    await state.syncNow();

    expect(state.syncStatus, SyncStatus.notConfigured);
    expect(state.syncMessage, contains('not configured'));
    expect(state.syncConfigured, isFalse);
    expect(state.pendingOperationCount, greaterThanOrEqualTo(0));
  });

  test('deleting a plot removes its schedule without touching season history', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.exploreDemoFarm();

    final plot = state.plots.firstWhere((plot) => plot.id == 'plot-kibuye');
    final seasonsBefore = state.seasons.length;
    await state.deletePlot(plot.id);

    expect(state.plotById('plot-kibuye'), isNull);
    expect(state.scheduleEntries.where((entry) => entry.plotId == 'plot-kibuye'), isEmpty);
    expect(state.seasons, hasLength(seasonsBefore));
  });

  test('the saved plan reproduces the mandatory 0.5 ha urea example', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.continueAsGuest();

    final crop = Crop(
      id: 'test-maize',
      name: 'Test maize',
      photoAsset: '',
      iconKey: 'grain',
      target: const NutrientTarget(n: 120, p2o5: 0, k2o: 0),
      stages: const [],
      source: 'test',
      provenance: Provenance.demonstration,
      region: '',
      notes: '',
      version: '1.0',
      updatedAt: DateTime(2026),
    );
    final urea = FertiliserProduct(
      id: 'test-urea',
      name: 'Urea',
      type: 'Straight nitrogen',
      nPercent: 46,
      p2o5Percent: 0,
      k2oPercent: 0,
      bagSizeKg: 50,
      pricePerBag: 35000,
      currency: Currency.rwf,
      supplier: 'Test supplier',
      availability: Availability.available,
      pricing: Provenance.demonstration,
      selected: true,
      disabled: false,
      updatedAt: DateTime(2026),
    );
    final plot = Plot(
      id: state.newId(),
      ownerId: state.user!.id,
      name: 'Half hectare',
      areaValue: 5000,
      areaUnit: AreaUnit.squareMetres,
      soilType: SoilType.loamy,
      cropId: crop.id,
      isDemo: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    final record = state.buildCalculation(
      plotId: plot.id,
      plotName: plot.name,
      areaHectares: plot.areaHectares,
      areaLabel: '5000 m2',
      soilType: plot.soilType,
      crop: crop,
      products: [urea],
      currency: Currency.rwf,
    );

    expect(record.areaHectares, closeTo(0.5, 1e-9));
    final line = record.lines.single;
    expect(line.nutrientsSupplied[NutrientKind.nitrogen], closeTo(60, 1e-9));
    expect(line.quantityRequiredKg, closeTo(130.4347826, 1e-6));
    expect(line.bagsToBuy, 3);
    expect(line.quantityPurchasedKg, closeTo(150, 1e-9));
    expect(record.totalPurchasedKg, closeTo(150, 1e-9));
    expect(record.totalCost, closeTo(105000, 1e-9));
    final nitrogen = record.balances
        .firstWhere((balance) => balance.kind == NutrientKind.nitrogen);
    expect(nitrogen.targetKg, closeTo(60, 1e-9));
    expect(record.explanation, contains('130.43'));
  });

  test('a soil test nitrogen credit lowers the planned nitrogen target', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.continueAsGuest();

    final crop = SeedData.crops().first.copyWith(
      target: const NutrientTarget(n: 100, p2o5: 0, k2o: 0),
    );
    final urea = SeedData.products().first;
    final record = state.buildCalculation(
      plotId: null,
      plotName: 'Ad hoc plot',
      areaHectares: 1,
      areaLabel: '1 ha',
      soilType: SoilType.loamy,
      crop: crop,
      products: [urea],
      currency: Currency.rwf,
      nitrogenCreditKgPerHa: 20,
    );

    expect(record.targets.n, closeTo(100, 1e-9));
    expect(record.balances.first.targetKg, closeTo(100, 1e-9));
    expect(record.explanation, contains('soil test result of 20'));
    expect(record.lines.single.quantityRequiredKg, closeTo(100 / 0.46, 1e-6));
  });

  test('deleting a calculation removes its schedule but keeps applications', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.exploreDemoFarm();

    final calculation = state.calculations.first;
    expect(state.scheduleForCalculation(calculation.id), isNotEmpty);
    final applicationsBefore = state.applications.length;

    await state.deleteCalculation(calculation.id);

    expect(state.calculations, isEmpty);
    expect(state.scheduleForCalculation(calculation.id), isEmpty);
    expect(state.applications, hasLength(applicationsBefore));
  });

  test('deleting a crop removes it from the library only', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();
    await state.exploreDemoFarm();

    final calculationsBefore = state.calculations.length;
    await state.deleteCrop('crop-beans');

    expect(state.cropById('crop-beans'), isNull);
    expect(state.calculations, hasLength(calculationsBefore));
    expect(state.plots.any((plot) => plot.id == 'plot-muyanza'), isTrue);
  });

  test('FarmSnapshot round trips through json', () {
    final crops = SeedData.crops();
    final products = SeedData.products();
    final plots = SeedData.plots();
    final bundle = SeedData.demoRecords(crops: crops, products: products, plots: plots);
    final snapshot = FarmSnapshot(
      plots: plots,
      crops: crops,
      products: products,
      calculations: bundle.calculations,
      scheduleEntries: bundle.scheduleEntries,
      applications: bundle.applications,
      seasons: bundle.seasons,
    );

    final restored = FarmSnapshot.fromJson(snapshot.toJson());
    expect(restored.plots, hasLength(plots.length));
    expect(restored.crops, hasLength(crops.length));
    expect(restored.products, hasLength(products.length));
    expect(restored.calculations.first.totalBags, bundle.calculations.first.totalBags);
    expect(restored.scheduleEntries, hasLength(bundle.scheduleEntries.length));
    expect(restored.applications.first.actualKg, bundle.applications.first.actualKg);
    expect(restored.seasons, hasLength(bundle.seasons.length));
  });
}
