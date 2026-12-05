import '../engine/calculation_engine.dart';
import '../engine/explanation_engine.dart';
import '../engine/schedule_planner.dart';
import '../models/models.dart';

const String demoOwnerId = 'demo-owner';
const String systemOwnerId = 'system';

class SeedData {
  static List<Crop> crops() {
    final now = DateTime(2026, 9, 1);
    return [
      Crop(
        id: 'crop-maize',
        name: 'Maize',
        photoAsset: 'assets/images/maize.jpg',
        iconKey: 'grain',
        target: const NutrientTarget(n: 120, p2o5: 60, k2o: 40),
        stages: const [
          GrowthStage(
            key: 'basal',
            name: 'Basal at planting',
            dayAfterPlanting: 0,
            nShare: 0.15,
            pShare: 1.0,
            kShare: 0.5,
            method: 'Place in the planting hole, away from direct contact with the seed',
          ),
          GrowthStage(
            key: 'topdress-early',
            name: 'Top dressing at four weeks',
            dayAfterPlanting: 28,
            nShare: 0.5,
            pShare: 0,
            kShare: 0.3,
            method: 'Broadcast between rows and cover with soil',
          ),
          GrowthStage(
            key: 'topdress-late',
            name: 'Top dressing at eight weeks',
            dayAfterPlanting: 56,
            nShare: 0.35,
            pShare: 0,
            kShare: 0.2,
            method: 'Apply along the rows and cover with soil',
          ),
        ],
        source: 'Demonstration recommendation modelled on common East African extension guidance',
        provenance: Provenance.demonstration,
        region: 'East African highlands, medium rainfall',
        notes: 'Confirm with a soil test before buying fertiliser for a new field.',
        version: '1.0',
        updatedAt: now,
      ),
      Crop(
        id: 'crop-beans',
        name: 'Common beans',
        photoAsset: 'assets/images/beans.jpg',
        iconKey: 'circle',
        target: const NutrientTarget(n: 40, p2o5: 50, k2o: 30),
        stages: const [
          GrowthStage(
            key: 'basal',
            name: 'Basal at planting',
            dayAfterPlanting: 0,
            nShare: 0.3,
            pShare: 1.0,
            kShare: 0.5,
            method: 'Apply in the planting hole at a safe distance from the seed',
          ),
          GrowthStage(
            key: 'topdress',
            name: 'Top dressing at three weeks',
            dayAfterPlanting: 21,
            nShare: 0.7,
            pShare: 0,
            kShare: 0.5,
            method: 'Apply around the plants and cover lightly with soil',
          ),
        ],
        source: 'Demonstration recommendation modelled on common East African extension guidance',
        provenance: Provenance.demonstration,
        region: 'East African smallholder systems',
        notes: 'Beans fix nitrogen from the air, so targets are lower than for cereals.',
        version: '1.0',
        updatedAt: now,
      ),
      Crop(
        id: 'crop-potatoes',
        name: 'Irish potatoes',
        photoAsset: 'assets/images/potatoes.jpg',
        iconKey: 'spa',
        target: const NutrientTarget(n: 110, p2o5: 90, k2o: 120),
        stages: const [
          GrowthStage(
            key: 'basal',
            name: 'Basal at planting',
            dayAfterPlanting: 0,
            nShare: 0.25,
            pShare: 1.0,
            kShare: 0.4,
            method: 'Place under the ridges at planting',
          ),
          GrowthStage(
            key: 'first-hilling',
            name: 'First hilling at thirty days',
            dayAfterPlanting: 30,
            nShare: 0.45,
            pShare: 0,
            kShare: 0.35,
            method: 'Apply before hilling and cover with soil',
          ),
          GrowthStage(
            key: 'second-hilling',
            name: 'Second hilling at fifty-five days',
            dayAfterPlanting: 55,
            nShare: 0.3,
            pShare: 0,
            kShare: 0.25,
            method: 'Apply along the ridges and cover with soil',
          ),
        ],
        source: 'Demonstration recommendation modelled on common East African extension guidance',
        provenance: Provenance.demonstration,
        region: 'Volcanic and loamy highland soils',
        notes: 'Potassium demand is high for tuber fill, so potash targets are larger than for cereals.',
        version: '1.0',
        updatedAt: now,
      ),
      Crop(
        id: 'crop-tomatoes',
        name: 'Tomatoes',
        photoAsset: 'assets/images/tomatoes.jpg',
        iconKey: 'scatter_plot',
        target: const NutrientTarget(n: 150, p2o5: 100, k2o: 120),
        stages: const [
          GrowthStage(
            key: 'basal',
            name: 'Basal at transplanting',
            dayAfterPlanting: 0,
            nShare: 0.2,
            pShare: 1.0,
            kShare: 0.4,
            method: 'Mix into the planting hole and water in',
          ),
          GrowthStage(
            key: 'flowering',
            name: 'First flowering at four weeks',
            dayAfterPlanting: 28,
            nShare: 0.45,
            pShare: 0,
            kShare: 0.3,
            method: 'Apply to moist soil and irrigate afterwards',
          ),
          GrowthStage(
            key: 'fruiting',
            name: 'Fruit development at seven weeks',
            dayAfterPlanting: 49,
            nShare: 0.35,
            pShare: 0,
            kShare: 0.3,
            method: 'Apply between rows and irrigate',
          ),
        ],
        source: 'Demonstration recommendation modelled on common horticultural guidance',
        provenance: Provenance.demonstration,
        region: 'Irrigated smallholder horticulture',
        notes: 'Split nitrogen to avoid heavy vegetative growth before fruit sets.',
        version: '1.0',
        updatedAt: now,
      ),
      Crop(
        id: 'crop-rice',
        name: 'Rice',
        photoAsset: 'assets/images/rice.jpg',
        iconKey: 'water_drop',
        target: const NutrientTarget(n: 100, p2o5: 40, k2o: 40),
        stages: const [
          GrowthStage(
            key: 'basal',
            name: 'Basal before transplanting',
            dayAfterPlanting: 0,
            nShare: 0.2,
            pShare: 1.0,
            kShare: 0.5,
            method: 'Incorporate into the puddled soil before transplanting',
          ),
          GrowthStage(
            key: 'tillering',
            name: 'Active tillering at twenty-one days',
            dayAfterPlanting: 21,
            nShare: 0.45,
            pShare: 0,
            kShare: 0.25,
            method: 'Broadcast into standing water',
          ),
          GrowthStage(
            key: 'panicle',
            name: 'Panicle formation at fifty days',
            dayAfterPlanting: 50,
            nShare: 0.35,
            pShare: 0,
            kShare: 0.25,
            method: 'Broadcast into standing water',
          ),
        ],
        source: 'Demonstration recommendation modelled on common irrigated rice guidance',
        provenance: Provenance.demonstration,
        region: 'Irrigated lowland rice systems',
        notes: 'Irrigation water management strongly affects how much nitrogen the crop takes up.',
        version: '1.0',
        updatedAt: now,
      ),
      Crop(
        id: 'crop-leafy',
        name: 'Leafy vegetables',
        photoAsset: 'assets/images/vegetables.jpg',
        iconKey: 'eco',
        target: const NutrientTarget(n: 90, p2o5: 50, k2o: 60),
        stages: const [
          GrowthStage(
            key: 'basal',
            name: 'Basal at transplanting',
            dayAfterPlanting: 0,
            nShare: 0.4,
            pShare: 1.0,
            kShare: 0.6,
            method: 'Mix into the planting hole',
          ),
          GrowthStage(
            key: 'side-dress',
            name: 'Side dressing at twenty-five days',
            dayAfterPlanting: 25,
            nShare: 0.6,
            pShare: 0,
            kShare: 0.4,
            method: 'Apply between rows and water in',
          ),
        ],
        source: 'Demonstration recommendation modelled on common market gardening guidance',
        provenance: Provenance.demonstration,
        region: 'Urban and peri-urban market gardens',
        notes: 'Short cropping cycles mean small, frequent nitrogen applications work best.',
        version: '1.0',
        updatedAt: now,
      ),
    ];
  }

  static List<FertiliserProduct> products() {
    final now = DateTime(2026, 9, 1);
    return [
      FertiliserProduct(
        id: 'product-urea',
        name: 'Urea',
        type: 'Straight nitrogen',
        nPercent: 46,
        p2o5Percent: 0,
        k2oPercent: 0,
        bagSizeKg: 50,
        pricePerBag: 35000,
        currency: Currency.rwf,
        supplier: 'District agro dealer',
        availability: Availability.available,
        pricing: Provenance.demonstration,
        selected: true,
        disabled: false,
        updatedAt: now,
        notes: 'Highest nitrogen share of the straight fertilisers stocked locally.',
      ),
      FertiliserProduct(
        id: 'product-dap',
        name: 'DAP',
        type: 'Phosphate starter',
        nPercent: 18,
        p2o5Percent: 46,
        k2oPercent: 0,
        bagSizeKg: 50,
        pricePerBag: 48000,
        currency: Currency.rwf,
        supplier: 'District agro dealer',
        availability: Availability.available,
        pricing: Provenance.demonstration,
        selected: true,
        disabled: false,
        updatedAt: now,
        notes: 'Common basal fertiliser; also contributes nitrogen that must be counted.',
      ),
      FertiliserProduct(
        id: 'product-mop',
        name: 'MOP',
        type: 'Straight potash',
        nPercent: 0,
        p2o5Percent: 0,
        k2oPercent: 60,
        bagSizeKg: 50,
        pricePerBag: 45000,
        currency: Currency.rwf,
        supplier: 'District agro dealer',
        availability: Availability.limited,
        pricing: Provenance.demonstration,
        selected: true,
        disabled: false,
        updatedAt: now,
        notes: 'Main local source of potash.',
      ),
      FertiliserProduct(
        id: 'product-npk',
        name: 'NPK 17-17-17',
        type: 'Compound blend',
        nPercent: 17,
        p2o5Percent: 17,
        k2oPercent: 17,
        bagSizeKg: 50,
        pricePerBag: 42000,
        currency: Currency.rwf,
        supplier: 'Cooperative supply store',
        availability: Availability.available,
        pricing: Provenance.demonstration,
        selected: true,
        disabled: false,
        updatedAt: now,
        notes: 'Balanced compound fertiliser suitable for basal use.',
      ),
      FertiliserProduct(
        id: 'product-can',
        name: 'CAN',
        type: 'Straight nitrogen',
        nPercent: 26,
        p2o5Percent: 0,
        k2oPercent: 0,
        bagSizeKg: 50,
        pricePerBag: 32000,
        currency: Currency.rwf,
        supplier: 'Cooperative supply store',
        availability: Availability.available,
        pricing: Provenance.demonstration,
        selected: false,
        disabled: false,
        updatedAt: now,
        notes: 'Gentler nitrogen source for top dressing on acidic soils.',
      ),
      FertiliserProduct(
        id: 'product-tsp',
        name: 'TSP',
        type: 'Phosphate straight',
        nPercent: 0,
        p2o5Percent: 46,
        k2oPercent: 0,
        bagSizeKg: 50,
        pricePerBag: 44000,
        currency: Currency.rwf,
        supplier: 'District agro dealer',
        availability: Availability.limited,
        pricing: Provenance.demonstration,
        selected: false,
        disabled: false,
        updatedAt: now,
        notes: 'Phosphate without nitrogen, useful when blends already supply too much nitrogen.',
      ),
    ];
  }

  static List<Plot> plots() {
    final now = DateTime(2026, 9, 1);
    return [
      Plot(
        id: 'plot-kibuye',
        ownerId: demoOwnerId,
        name: 'Kibuye hill plot',
        areaValue: 0.5,
        areaUnit: AreaUnit.hectares,
        soilType: SoilType.loamy,
        cropId: 'crop-maize',
        plantingDate: DateTime(2026, 9, 12),
        expectedHarvestDate: DateTime(2027, 1, 20),
        location: 'Kibuye hill, twelve minutes from the cooperatives market',
        notes: 'Sloping ground with good drainage. Rotate with beans next season.',
        photoAsset: 'assets/images/field.jpg',
        isDemo: true,
        createdAt: now,
        updatedAt: now,
      ),
      Plot(
        id: 'plot-muyanza',
        ownerId: demoOwnerId,
        name: 'Muyanza bean plot',
        areaValue: 25,
        areaUnit: AreaUnit.ares,
        soilType: SoilType.clay,
        cropId: 'crop-beans',
        plantingDate: DateTime(2026, 10, 5),
        expectedHarvestDate: DateTime(2027, 1, 10),
        location: 'Muyanza valley, below the tea station road',
        notes: 'Clay soil holds water for long periods, so avoid heavy basal applications before rains.',
        photoAsset: 'assets/images/beans.jpg',
        isDemo: true,
        createdAt: now,
        updatedAt: now,
      ),
      Plot(
        id: 'plot-garden',
        ownerId: demoOwnerId,
        name: 'Home vegetable garden',
        areaValue: 1200,
        areaUnit: AreaUnit.squareMetres,
        soilType: SoilType.sandy,
        cropId: 'crop-leafy',
        plantingDate: DateTime(2026, 10, 18),
        location: 'Beside the family house, irrigated by hand twice a week',
        notes: 'Sandy soil loses nutrients quickly, so small and frequent applications are better.',
        photoAsset: 'assets/images/vegetables.jpg',
        isDemo: true,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }

  static DemoBundle demoRecords({
    required List<Crop> crops,
    required List<FertiliserProduct> products,
    required List<Plot> plots,
  }) {
    final calculationAt = DateTime(2026, 10, 10, 9, 30);
    final maize = crops.firstWhere((crop) => crop.id == 'crop-maize');
    final plot = plots.firstWhere((p) => p.id == 'plot-kibuye');
    final selected = products
        .where((product) => product.selected && product.id != 'product-tsp')
        .toList();

    final result = CalculationEngine.solve(
      input: CalculationInput(
        areaHectares: plot.areaHectares,
        targetsPerHectare: maize.target,
        products: selected,
      ),
    );

    final explanation = ExplanationEngine.paragraphs(
      plotName: plot.name,
      areaHectares: plot.areaHectares,
      cropName: maize.name,
      targetsPerHectare: maize.target,
      result: result,
      currency: Currency.rwf,
    ).join('\n\n');

    final calculation = CalculationRecord(
      id: 'calc-demo-maize',
      ownerId: demoOwnerId,
      plotId: plot.id,
      plotName: plot.name,
      areaHectares: plot.areaHectares,
      areaLabel: '0.50 ha',
      soilType: UnitLabels.soil[plot.soilType] ?? '',
      cropId: maize.id,
      cropName: maize.name,
      targets: maize.target,
      lines: result.lines,
      balances: result.balances,
      totalCost: result.totalCost,
      totalBags: result.totalBags,
      totalRequiredKg: result.totalRequiredKg,
      totalPurchasedKg: result.totalPurchasedKg,
      currency: Currency.rwf,
      method: CalculationEngine.methodDescription.join(' '),
      explanation: explanation,
      warnings: result.warnings,
      sourceLabel: maize.source,
      provenance: maize.provenance,
      createdAt: calculationAt,
      isDemo: true,
      plantingDate: plot.plantingDate,
      notes: 'First plan for the current maize season.',
    );

    final scheduleItems = SchedulePlanner.plan(result: result, stages: maize.stages);
    final schedule = <ScheduleEntry>[];
    for (final item in scheduleItems) {
      final date = plot.plantingDate == null
          ? calculationAt.add(Duration(days: item.dayAfterPlanting))
          : plot.plantingDate!.add(Duration(days: item.dayAfterPlanting));
      schedule.add(ScheduleEntry(
        id: 'sched-${item.stageKey}-${item.productId}',
        ownerId: demoOwnerId,
        calculationId: calculation.id,
        plotId: plot.id,
        plotName: plot.name,
        cropName: maize.name,
        productId: item.productId,
        productName: item.productName,
        productLabel: item.productLabel,
        stageKey: item.stageKey,
        stageName: item.stageName,
        date: date,
        quantityKg: item.quantityKg,
        status: ScheduleStatus.planned,
        method: item.method,
        datesEstimated: plot.plantingDate == null,
        reminderEnabled: true,
      ));
    }

    schedule.sort((a, b) => a.date.compareTo(b.date));
    final completedEntry = schedule.first;
    final completedSchedule = <ScheduleEntry>[
      completedEntry.copyWith(
        status: ScheduleStatus.completed,
        completedAt: completedEntry.date.add(const Duration(hours: 3)),
      ),
      ...schedule.skip(1),
    ];

    final applications = <ApplicationRecord>[
      ApplicationRecord(
        id: 'app-demo-basal',
        ownerId: demoOwnerId,
        scheduleEntryId: completedEntry.id,
        plotId: plot.id,
        plotName: plot.name,
        cropName: maize.name,
        productId: completedEntry.productId,
        productName: completedEntry.productName,
        productLabel: completedEntry.productLabel,
        stageName: completedEntry.stageName,
        plannedKg: completedEntry.quantityKg,
        actualKg: (completedEntry.quantityKg * 10).roundToDouble() / 10,
        date: completedEntry.date,
        createdAt: completedEntry.date.add(const Duration(hours: 3)),
        isDemo: true,
        notes: 'Applied with a neighbour knapsack sprayer before the light rain.',
      ),
    ];

    final seasons = <SeasonRecord>[
      SeasonRecord(
        id: 'season-demo-2025',
        ownerId: demoOwnerId,
        name: '2025 wet season',
        plotId: plot.id,
        plotName: plot.name,
        cropName: maize.name,
        plantingDate: DateTime(2025, 9, 15),
        harvestDate: DateTime(2026, 1, 28),
        harvestQuantity: 2100,
        yieldUnit: 'kg',
        plannedSpend: 120000,
        actualSpend: 131500,
        observations: 'Good rainfall, but the second top dressing was applied late.',
        isDemo: true,
        createdAt: DateTime(2026, 2, 2),
      ),
      SeasonRecord(
        id: 'season-demo-2026a',
        ownerId: demoOwnerId,
        name: '2026 dry season',
        plotId: 'plot-garden',
        plotName: 'Home vegetable garden',
        cropName: 'Leafy vegetables',
        plantingDate: DateTime(2026, 3, 4),
        harvestDate: DateTime(2026, 5, 22),
        harvestQuantity: 640,
        yieldUnit: 'kg',
        plannedSpend: 42000,
        actualSpend: 38500,
        observations: 'Hand irrigation twice a week held up well through the dry weeks.',
        isDemo: true,
        createdAt: DateTime(2026, 6, 1),
      ),
    ];

    return DemoBundle(
      calculations: [calculation],
      scheduleEntries: completedSchedule,
      applications: applications,
      seasons: seasons,
    );
  }
}

class DemoBundle {
  const DemoBundle({
    required this.calculations,
    required this.scheduleEntries,
    required this.applications,
    required this.seasons,
  });

  final List<CalculationRecord> calculations;
  final List<ScheduleEntry> scheduleEntries;
  final List<ApplicationRecord> applications;
  final List<SeasonRecord> seasons;
}
