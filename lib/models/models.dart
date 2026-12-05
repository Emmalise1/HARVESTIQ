import 'package:flutter/material.dart';

enum AreaUnit { squareMetres, ares, hectares, acres }

enum WeightUnit { kilograms, pounds }

enum SoilType { sandy, clay, loamy, silty, volcanic, other }

enum Currency { rwf, usd, kes, ugx, tzs, ghs, ngn, zar }

enum NutrientKind { nitrogen, phosphate, potash }

enum Availability { available, limited, unavailable }

enum Provenance { verified, demonstration }

enum ScheduleStatus { planned, completed, skipped }

enum SessionMode { guest, localAccount, cloudAccount, demo }

class UnitLabels {
  static const Map<AreaUnit, String> area = {
    AreaUnit.squareMetres: 'm2',
    AreaUnit.ares: 'ares',
    AreaUnit.hectares: 'ha',
    AreaUnit.acres: 'acres',
  };

  static const Map<AreaUnit, String> areaLong = {
    AreaUnit.squareMetres: 'Square metres',
    AreaUnit.ares: 'Ares',
    AreaUnit.hectares: 'Hectares',
    AreaUnit.acres: 'Acres',
  };

  static const Map<SoilType, String> soil = {
    SoilType.sandy: 'Sandy',
    SoilType.clay: 'Clay',
    SoilType.loamy: 'Loamy',
    SoilType.silty: 'Silty',
    SoilType.volcanic: 'Volcanic',
    SoilType.other: 'Other',
  };

  static const Map<NutrientKind, String> nutrient = {
    NutrientKind.nitrogen: 'N',
    NutrientKind.phosphate: 'P2O5',
    NutrientKind.potash: 'K2O',
  };

  static const Map<NutrientKind, String> nutrientLong = {
    NutrientKind.nitrogen: 'Nitrogen (N)',
    NutrientKind.phosphate: 'Phosphate (P2O5)',
    NutrientKind.potash: 'Potash (K2O)',
  };

  static const Map<Currency, String> currencySymbol = {
    Currency.rwf: 'RWF',
    Currency.usd: '\$',
    Currency.kes: 'KSh',
    Currency.ugx: 'USh',
    Currency.tzs: 'TSh',
    Currency.ghs: 'GH¢',
    Currency.ngn: '₦',
    Currency.zar: 'R',
  };

  static const Map<WeightUnit, String> weight = {
    WeightUnit.kilograms: 'kg',
    WeightUnit.pounds: 'lb',
  };

  static const Map<Availability, String> availability = {
    Availability.available: 'Available',
    Availability.limited: 'Limited stock',
    Availability.unavailable: 'Unavailable',
  };

  static const Map<Provenance, String> provenance = {
    Provenance.verified: 'Verified',
    Provenance.demonstration: 'Demonstration data',
  };
}

class NutrientTarget {
  const NutrientTarget({required this.n, required this.p2o5, required this.k2o});

  final double n;
  final double p2o5;
  final double k2o;

  double of(NutrientKind kind) => switch (kind) {
        NutrientKind.nitrogen => n,
        NutrientKind.phosphate => p2o5,
        NutrientKind.potash => k2o,
      };

  NutrientTarget copyWith({double? n, double? p2o5, double? k2o}) =>
      NutrientTarget(n: n ?? this.n, p2o5: p2o5 ?? this.p2o5, k2o: k2o ?? this.k2o);

  Map<String, dynamic> toJson() => {'n': n, 'p2o5': p2o5, 'k2o': k2o};

  factory NutrientTarget.fromJson(Map<String, dynamic> json) => NutrientTarget(
        n: (json['n'] as num?)?.toDouble() ?? 0,
        p2o5: (json['p2o5'] as num?)?.toDouble() ?? 0,
        k2o: (json['k2o'] as num?)?.toDouble() ?? 0,
      );
}

class GrowthStage {
  const GrowthStage({
    required this.key,
    required this.name,
    required this.dayAfterPlanting,
    required this.nShare,
    required this.pShare,
    required this.kShare,
    this.method = '',
  });

  final String key;
  final String name;
  final int dayAfterPlanting;
  final double nShare;
  final double pShare;
  final double kShare;
  final String method;

  double shareOf(NutrientKind kind) => switch (kind) {
        NutrientKind.nitrogen => nShare,
        NutrientKind.phosphate => pShare,
        NutrientKind.potash => kShare,
      };

  Map<String, dynamic> toJson() => {
        'key': key,
        'name': name,
        'day': dayAfterPlanting,
        'n': nShare,
        'p': pShare,
        'k': kShare,
        'method': method,
      };

  factory GrowthStage.fromJson(Map<String, dynamic> json) => GrowthStage(
        key: json['key'] as String? ?? '',
        name: json['name'] as String? ?? '',
        dayAfterPlanting: (json['day'] as num?)?.toInt() ?? 0,
        nShare: (json['n'] as num?)?.toDouble() ?? 0,
        pShare: (json['p'] as num?)?.toDouble() ?? 0,
        kShare: (json['k'] as num?)?.toDouble() ?? 0,
        method: json['method'] as String? ?? '',
      );
}

class Crop {
  Crop({
    required this.id,
    required this.name,
    required this.photoAsset,
    required this.iconKey,
    required this.target,
    required this.stages,
    required this.source,
    required this.provenance,
    required this.region,
    required this.notes,
    required this.version,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String photoAsset;
  final String iconKey;
  final NutrientTarget target;
  final List<GrowthStage> stages;
  final String source;
  final Provenance provenance;
  final String region;
  final String notes;
  final String version;
  final DateTime updatedAt;

  Crop copyWith({
    NutrientTarget? target,
    List<GrowthStage>? stages,
    String? source,
    Provenance? provenance,
    String? region,
    String? notes,
    String? version,
    String? name,
    DateTime? updatedAt,
  }) =>
      Crop(
        id: id,
        name: name ?? this.name,
        photoAsset: photoAsset,
        iconKey: iconKey,
        target: target ?? this.target,
        stages: stages ?? this.stages,
        source: source ?? this.source,
        provenance: provenance ?? this.provenance,
        region: region ?? this.region,
        notes: notes ?? this.notes,
        version: version ?? this.version,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'photoAsset': photoAsset,
        'icon': iconKey,
        'target': target.toJson(),
        'stages': stages.map((s) => s.toJson()).toList(),
        'source': source,
        'provenance': provenance.name,
        'region': region,
        'notes': notes,
        'version': version,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Crop.fromJson(Map<String, dynamic> json) => Crop(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        photoAsset: json['photoAsset'] as String? ?? '',
        iconKey: json['icon'] as String? ?? 'eco',
        target: NutrientTarget.fromJson((json['target'] as Map?)?.cast<String, dynamic>() ?? {}),
        stages: ((json['stages'] as List?) ?? [])
            .map((s) => GrowthStage.fromJson((s as Map).cast<String, dynamic>()))
            .toList(),
        source: json['source'] as String? ?? '',
        provenance: Provenance.values.asNameMap()[json['provenance']] ?? Provenance.demonstration,
        region: json['region'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        version: json['version'] as String? ?? '1.0',
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime(2026),
      );
}

class FertiliserProduct {
  const FertiliserProduct({
    required this.id,
    required this.name,
    required this.type,
    required this.nPercent,
    required this.p2o5Percent,
    required this.k2oPercent,
    required this.bagSizeKg,
    required this.pricePerBag,
    required this.currency,
    required this.supplier,
    required this.availability,
    required this.pricing,
    required this.selected,
    required this.disabled,
    required this.updatedAt,
    this.notes = '',
  });

  final String id;
  final String name;
  final String type;
  final double nPercent;
  final double p2o5Percent;
  final double k2oPercent;
  final double bagSizeKg;
  final double pricePerBag;
  final Currency currency;
  final String supplier;
  final Availability availability;
  final Provenance pricing;
  final bool selected;
  final bool disabled;
  final String notes;
  final DateTime updatedAt;

  double get nFraction => nPercent / 100;
  double get p2o5Fraction => p2o5Percent / 100;
  double get k2oFraction => k2oPercent / 100;

  double get pricePerKg => bagSizeKg > 0 ? pricePerBag / bagSizeKg : 0;

  double fractionOf(NutrientKind kind) => switch (kind) {
        NutrientKind.nitrogen => nFraction,
        NutrientKind.phosphate => p2o5Fraction,
        NutrientKind.potash => k2oFraction,
      };

  String get label =>
      '${nPercent.toStringAsFixed(0)}-${p2o5Percent.toStringAsFixed(0)}-${k2oPercent.toStringAsFixed(0)}';

  bool get hasPrice => pricePerBag > 0 && bagSizeKg > 0;

  bool get compositionValid {
    final values = [nPercent, p2o5Percent, k2oPercent, bagSizeKg];
    if (values.any((v) => !v.isFinite || v < 0)) return false;
    if (nPercent > 100 || p2o5Percent > 100 || k2oPercent > 100) return false;
    if (nPercent + p2o5Percent + k2oPercent > 100) return false;
    return bagSizeKg > 0 && bagSizeKg <= 2000;
  }

  FertiliserProduct copyWith({
    String? name,
    String? type,
    double? nPercent,
    double? p2o5Percent,
    double? k2oPercent,
    double? bagSizeKg,
    double? pricePerBag,
    Currency? currency,
    String? supplier,
    Availability? availability,
    Provenance? pricing,
    bool? selected,
    bool? disabled,
    String? notes,
    DateTime? updatedAt,
  }) =>
      FertiliserProduct(
        id: id,
        name: name ?? this.name,
        type: type ?? this.type,
        nPercent: nPercent ?? this.nPercent,
        p2o5Percent: p2o5Percent ?? this.p2o5Percent,
        k2oPercent: k2oPercent ?? this.k2oPercent,
        bagSizeKg: bagSizeKg ?? this.bagSizeKg,
        pricePerBag: pricePerBag ?? this.pricePerBag,
        currency: currency ?? this.currency,
        supplier: supplier ?? this.supplier,
        availability: availability ?? this.availability,
        pricing: pricing ?? this.pricing,
        selected: selected ?? this.selected,
        disabled: disabled ?? this.disabled,
        notes: notes ?? this.notes,
        updatedAt: updatedAt ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'n': nPercent,
        'p': p2o5Percent,
        'k': k2oPercent,
        'bag': bagSizeKg,
        'price': pricePerBag,
        'currency': currency.name,
        'supplier': supplier,
        'availability': availability.name,
        'pricing': pricing.name,
        'selected': selected,
        'disabled': disabled,
        'notes': notes,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory FertiliserProduct.fromJson(Map<String, dynamic> json) => FertiliserProduct(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        type: json['type'] as String? ?? '',
        nPercent: (json['n'] as num?)?.toDouble() ?? 0,
        p2o5Percent: (json['p'] as num?)?.toDouble() ?? 0,
        k2oPercent: (json['k'] as num?)?.toDouble() ?? 0,
        bagSizeKg: (json['bag'] as num?)?.toDouble() ?? 0,
        pricePerBag: (json['price'] as num?)?.toDouble() ?? 0,
        currency: Currency.values.asNameMap()[json['currency']] ?? Currency.rwf,
        supplier: json['supplier'] as String? ?? '',
        availability: Availability.values.asNameMap()[json['availability']] ?? Availability.available,
        pricing: Provenance.values.asNameMap()[json['pricing']] ?? Provenance.demonstration,
        selected: json['selected'] as bool? ?? true,
        disabled: json['disabled'] as bool? ?? false,
        notes: json['notes'] as String? ?? '',
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime(2026),
      );
}

class Plot {
  const Plot({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.areaValue,
    required this.areaUnit,
    required this.soilType,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
    this.cropId,
    this.plantingDate,
    this.expectedHarvestDate,
    this.location = '',
    this.notes = '',
    this.photoAsset = '',
    this.archived = false,
  });

  final String id;
  final String ownerId;
  final String name;
  final double areaValue;
  final AreaUnit areaUnit;
  final SoilType soilType;
  final String? cropId;
  final DateTime? plantingDate;
  final DateTime? expectedHarvestDate;
  final String location;
  final String notes;
  final String photoAsset;
  final bool archived;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get areaSquareMetres => switch (areaUnit) {
        AreaUnit.squareMetres => areaValue,
        AreaUnit.ares => areaValue * 100,
        AreaUnit.hectares => areaValue * 10000,
        AreaUnit.acres => areaValue * 4046.8564224,
      };

  double get areaHectares => areaSquareMetres / 10000;

  Plot copyWith({
    String? name,
    double? areaValue,
    AreaUnit? areaUnit,
    SoilType? soilType,
    String? cropId,
    DateTime? plantingDate,
    DateTime? expectedHarvestDate,
    String? location,
    String? notes,
    String? photoAsset,
    bool? archived,
    bool clearPlantingDate = false,
    bool clearHarvestDate = false,
    bool clearCrop = false,
    DateTime? updatedAt,
  }) =>
      Plot(
        id: id,
        ownerId: ownerId,
        name: name ?? this.name,
        areaValue: areaValue ?? this.areaValue,
        areaUnit: areaUnit ?? this.areaUnit,
        soilType: soilType ?? this.soilType,
        cropId: clearCrop ? null : (cropId ?? this.cropId),
        plantingDate: clearPlantingDate ? null : (plantingDate ?? this.plantingDate),
        expectedHarvestDate:
            clearHarvestDate ? null : (expectedHarvestDate ?? this.expectedHarvestDate),
        location: location ?? this.location,
        notes: notes ?? this.notes,
        photoAsset: photoAsset ?? this.photoAsset,
        archived: archived ?? this.archived,
        isDemo: isDemo,
        createdAt: createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'name': name,
        'areaValue': areaValue,
        'areaUnit': areaUnit.name,
        'soilType': soilType.name,
        'cropId': cropId,
        'plantingDate': plantingDate?.toIso8601String(),
        'expectedHarvestDate': expectedHarvestDate?.toIso8601String(),
        'location': location,
        'notes': notes,
        'photoAsset': photoAsset,
        'archived': archived,
        'isDemo': isDemo,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Plot.fromJson(Map<String, dynamic> json) => Plot(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String? ?? 'local',
        name: json['name'] as String? ?? '',
        areaValue: (json['areaValue'] as num?)?.toDouble() ?? 0,
        areaUnit: AreaUnit.values.asNameMap()[json['areaUnit']] ?? AreaUnit.hectares,
        soilType: SoilType.values.asNameMap()[json['soilType']] ?? SoilType.loamy,
        cropId: json['cropId'] as String?,
        plantingDate: DateTime.tryParse(json['plantingDate'] as String? ?? ''),
        expectedHarvestDate: DateTime.tryParse(json['expectedHarvestDate'] as String? ?? ''),
        location: json['location'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        photoAsset: json['photoAsset'] as String? ?? '',
        archived: json['archived'] as bool? ?? false,
        isDemo: json['isDemo'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2026),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime(2026),
      );
}

class ProductLine {
  const ProductLine({
    required this.productId,
    required this.name,
    required this.label,
    required this.type,
    required this.nPercent,
    required this.p2o5Percent,
    required this.k2oPercent,
    required this.bagSizeKg,
    required this.pricePerBag,
    required this.currency,
    required this.supplier,
    required this.quantityRequiredKg,
    required this.bagsToBuy,
    required this.cost,
    required this.looseCost,
    required this.nutrientsSupplied,
    required this.pricing,
  });

  final String productId;
  final String name;
  final String label;
  final String type;
  final double nPercent;
  final double p2o5Percent;
  final double k2oPercent;
  final double bagSizeKg;
  final double pricePerBag;
  final Currency currency;
  final String supplier;
  final double quantityRequiredKg;
  final int bagsToBuy;
  final double cost;
  final double looseCost;
  final Map<NutrientKind, double> nutrientsSupplied;
  final Provenance pricing;

  double get quantityPurchasedKg => bagsToBuy * bagSizeKg;
  double get unusedKg => quantityPurchasedKg - quantityRequiredKg;
  double get pricePerKg => bagSizeKg > 0 ? pricePerBag / bagSizeKg : 0;
  bool get hasPrice => pricePerBag > 0 && bagSizeKg > 0;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'label': label,
        'type': type,
        'n': nPercent,
        'p': p2o5Percent,
        'k': k2oPercent,
        'bag': bagSizeKg,
        'price': pricePerBag,
        'currency': currency.name,
        'supplier': supplier,
        'required': quantityRequiredKg,
        'bags': bagsToBuy,
        'cost': cost,
        'looseCost': looseCost,
        'supplied': nutrientsSupplied.map((k, v) => MapEntry(k.name, v)),
        'pricing': pricing.name,
      };

  factory ProductLine.fromJson(Map<String, dynamic> json) => ProductLine(
        productId: json['productId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        label: json['label'] as String? ?? '',
        type: json['type'] as String? ?? '',
        nPercent: (json['n'] as num?)?.toDouble() ?? 0,
        p2o5Percent: (json['p'] as num?)?.toDouble() ?? 0,
        k2oPercent: (json['k'] as num?)?.toDouble() ?? 0,
        bagSizeKg: (json['bag'] as num?)?.toDouble() ?? 0,
        pricePerBag: (json['price'] as num?)?.toDouble() ?? 0,
        currency: Currency.values.asNameMap()[json['currency']] ?? Currency.rwf,
        supplier: json['supplier'] as String? ?? '',
        quantityRequiredKg: (json['required'] as num?)?.toDouble() ?? 0,
        bagsToBuy: (json['bags'] as num?)?.toInt() ?? 0,
        cost: (json['cost'] as num?)?.toDouble() ?? 0,
        looseCost: (json['looseCost'] as num?)?.toDouble() ?? 0,
        nutrientsSupplied: ((json['supplied'] as Map?) ?? {}).map(
          (key, value) => MapEntry(
            NutrientKind.values.asNameMap()[key] ?? NutrientKind.nitrogen,
            (value as num).toDouble(),
          ),
        ),
        pricing: Provenance.values.asNameMap()[json['pricing']] ?? Provenance.demonstration,
      );
}

class NutrientBalance {
  const NutrientBalance({
    required this.kind,
    required this.targetKg,
    required this.suppliedKg,
    required this.coveredByProducts,
  });

  final NutrientKind kind;
  final double targetKg;
  final double suppliedKg;
  final List<String> coveredByProducts;

  double get difference => suppliedKg - targetKg;
  double get deficitKg => suppliedKg < targetKg ? targetKg - suppliedKg : 0;
  double get oversupplyKg => suppliedKg > targetKg ? suppliedKg - targetKg : 0;
  double get coverage => targetKg <= 0 ? 1 : suppliedKg / targetKg;
  bool get isCovered => deficitKg <= 1e-9;
  bool get hasOversupply => oversupplyKg > 1e-6;

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'target': targetKg,
        'supplied': suppliedKg,
        'coveredBy': coveredByProducts,
      };

  factory NutrientBalance.fromJson(Map<String, dynamic> json) => NutrientBalance(
        kind: NutrientKind.values.asNameMap()[json['kind']] ?? NutrientKind.nitrogen,
        targetKg: (json['target'] as num?)?.toDouble() ?? 0,
        suppliedKg: (json['supplied'] as num?)?.toDouble() ?? 0,
        coveredByProducts:
            ((json['coveredBy'] as List?) ?? []).map((e) => e.toString()).toList(),
      );
}

class CalculationRecord {
  const CalculationRecord({
    required this.id,
    required this.ownerId,
    required this.plotId,
    required this.plotName,
    required this.areaHectares,
    required this.areaLabel,
    required this.soilType,
    required this.cropId,
    required this.cropName,
    required this.targets,
    required this.lines,
    required this.balances,
    required this.totalCost,
    required this.totalBags,
    required this.totalRequiredKg,
    required this.totalPurchasedKg,
    required this.currency,
    required this.method,
    required this.explanation,
    required this.warnings,
    required this.sourceLabel,
    required this.provenance,
    required this.createdAt,
    required this.isDemo,
    this.plantingDate,
    this.notes = '',
  });

  final String id;
  final String ownerId;
  final String? plotId;
  final String plotName;
  final double areaHectares;
  final String areaLabel;
  final String soilType;
  final String? cropId;
  final String cropName;
  final NutrientTarget targets;
  final List<ProductLine> lines;
  final List<NutrientBalance> balances;
  final double totalCost;
  final int totalBags;
  final double totalRequiredKg;
  final double totalPurchasedKg;
  final Currency currency;
  final String method;
  final String explanation;
  final List<String> warnings;
  final String sourceLabel;
  final Provenance provenance;
  final DateTime createdAt;
  final bool isDemo;
  final DateTime? plantingDate;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'plotId': plotId,
        'plotName': plotName,
        'areaHectares': areaHectares,
        'areaLabel': areaLabel,
        'soilType': soilType,
        'cropId': cropId,
        'cropName': cropName,
        'targets': targets.toJson(),
        'lines': lines.map((l) => l.toJson()).toList(),
        'balances': balances.map((b) => b.toJson()).toList(),
        'totalCost': totalCost,
        'totalBags': totalBags,
        'totalRequiredKg': totalRequiredKg,
        'totalPurchasedKg': totalPurchasedKg,
        'currency': currency.name,
        'method': method,
        'explanation': explanation,
        'warnings': warnings,
        'sourceLabel': sourceLabel,
        'provenance': provenance.name,
        'createdAt': createdAt.toIso8601String(),
        'isDemo': isDemo,
        'plantingDate': plantingDate?.toIso8601String(),
        'notes': notes,
      };

  factory CalculationRecord.fromJson(Map<String, dynamic> json) => CalculationRecord(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String? ?? 'local',
        plotId: json['plotId'] as String?,
        plotName: json['plotName'] as String? ?? '',
        areaHectares: (json['areaHectares'] as num?)?.toDouble() ?? 0,
        areaLabel: json['areaLabel'] as String? ?? '',
        soilType: json['soilType'] as String? ?? '',
        cropId: json['cropId'] as String?,
        cropName: json['cropName'] as String? ?? '',
        targets: NutrientTarget.fromJson((json['targets'] as Map?)?.cast<String, dynamic>() ?? {}),
        lines: ((json['lines'] as List?) ?? [])
            .map((l) => ProductLine.fromJson((l as Map).cast<String, dynamic>()))
            .toList(),
        balances: ((json['balances'] as List?) ?? [])
            .map((b) => NutrientBalance.fromJson((b as Map).cast<String, dynamic>()))
            .toList(),
        totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0,
        totalBags: (json['totalBags'] as num?)?.toInt() ?? 0,
        totalRequiredKg: (json['totalRequiredKg'] as num?)?.toDouble() ?? 0,
        totalPurchasedKg: (json['totalPurchasedKg'] as num?)?.toDouble() ?? 0,
        currency: Currency.values.asNameMap()[json['currency']] ?? Currency.rwf,
        method: json['method'] as String? ?? '',
        explanation: json['explanation'] as String? ?? '',
        warnings: ((json['warnings'] as List?) ?? []).map((e) => e.toString()).toList(),
        sourceLabel: json['sourceLabel'] as String? ?? '',
        provenance: Provenance.values.asNameMap()[json['provenance']] ?? Provenance.demonstration,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2026),
        isDemo: json['isDemo'] as bool? ?? false,
        plantingDate: DateTime.tryParse(json['plantingDate'] as String? ?? ''),
        notes: json['notes'] as String? ?? '',
      );
}

class ScheduleEntry {
  const ScheduleEntry({
    required this.id,
    required this.ownerId,
    required this.calculationId,
    required this.plotId,
    required this.plotName,
    required this.cropName,
    required this.productId,
    required this.productName,
    required this.productLabel,
    required this.stageKey,
    required this.stageName,
    required this.date,
    required this.quantityKg,
    required this.status,
    required this.method,
    required this.datesEstimated,
    this.completedAt,
    this.reminderEnabled = true,
    this.notes = '',
  });

  final String id;
  final String ownerId;
  final String calculationId;
  final String plotId;
  final String plotName;
  final String cropName;
  final String productId;
  final String productName;
  final String productLabel;
  final String stageKey;
  final String stageName;
  final DateTime date;
  final double quantityKg;
  final ScheduleStatus status;
  final String method;
  final bool datesEstimated;
  final DateTime? completedAt;
  final bool reminderEnabled;
  final String notes;

  bool get overdue =>
      status == ScheduleStatus.planned && date.isBefore(DateTime.now());

  ScheduleEntry copyWith({
    DateTime? date,
    double? quantityKg,
    ScheduleStatus? status,
    bool? reminderEnabled,
    String? notes,
    DateTime? completedAt,
    bool clearCompleted = false,
  }) =>
      ScheduleEntry(
        id: id,
        ownerId: ownerId,
        calculationId: calculationId,
        plotId: plotId,
        plotName: plotName,
        cropName: cropName,
        productId: productId,
        productName: productName,
        productLabel: productLabel,
        stageKey: stageKey,
        stageName: stageName,
        date: date ?? this.date,
        quantityKg: quantityKg ?? this.quantityKg,
        status: status ?? this.status,
        method: method,
        datesEstimated: datesEstimated,
        completedAt: clearCompleted ? null : (completedAt ?? this.completedAt),
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'calculationId': calculationId,
        'plotId': plotId,
        'plotName': plotName,
        'cropName': cropName,
        'productId': productId,
        'productName': productName,
        'productLabel': productLabel,
        'stageKey': stageKey,
        'stageName': stageName,
        'date': date.toIso8601String(),
        'quantityKg': quantityKg,
        'status': status.name,
        'method': method,
        'datesEstimated': datesEstimated,
        'completedAt': completedAt?.toIso8601String(),
        'reminderEnabled': reminderEnabled,
        'notes': notes,
      };

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) => ScheduleEntry(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String? ?? 'local',
        calculationId: json['calculationId'] as String? ?? '',
        plotId: json['plotId'] as String? ?? '',
        plotName: json['plotName'] as String? ?? '',
        cropName: json['cropName'] as String? ?? '',
        productId: json['productId'] as String? ?? '',
        productName: json['productName'] as String? ?? '',
        productLabel: json['productLabel'] as String? ?? '',
        stageKey: json['stageKey'] as String? ?? '',
        stageName: json['stageName'] as String? ?? '',
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime(2026),
        quantityKg: (json['quantityKg'] as num?)?.toDouble() ?? 0,
        status: ScheduleStatus.values.asNameMap()[json['status']] ?? ScheduleStatus.planned,
        method: json['method'] as String? ?? '',
        datesEstimated: json['datesEstimated'] as bool? ?? true,
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
        reminderEnabled: json['reminderEnabled'] as bool? ?? true,
        notes: json['notes'] as String? ?? '',
      );
}

class RecordEdit {
  const RecordEdit({required this.at, required this.field, required this.from, required this.to});

  final DateTime at;
  final String field;
  final String from;
  final String to;

  Map<String, dynamic> toJson() =>
      {'at': at.toIso8601String(), 'field': field, 'from': from, 'to': to};

  factory RecordEdit.fromJson(Map<String, dynamic> json) => RecordEdit(
        at: DateTime.tryParse(json['at'] as String? ?? '') ?? DateTime(2026),
        field: json['field'] as String? ?? '',
        from: json['from'] as String? ?? '',
        to: json['to'] as String? ?? '',
      );
}

class ApplicationRecord {
  const ApplicationRecord({
    required this.id,
    required this.ownerId,
    required this.scheduleEntryId,
    required this.plotId,
    required this.plotName,
    required this.cropName,
    required this.productId,
    required this.productName,
    required this.productLabel,
    required this.stageName,
    required this.plannedKg,
    required this.actualKg,
    required this.date,
    required this.createdAt,
    required this.isDemo,
    this.notes = '',
    this.edits = const [],
  });

  final String id;
  final String ownerId;
  final String? scheduleEntryId;
  final String plotId;
  final String plotName;
  final String cropName;
  final String productId;
  final String productName;
  final String productLabel;
  final String stageName;
  final double plannedKg;
  final double actualKg;
  final DateTime date;
  final DateTime createdAt;
  final bool isDemo;
  final String notes;
  final List<RecordEdit> edits;

  double get differenceKg => actualKg - plannedKg;
  double get completion =>
      plannedKg <= 0 ? 0 : (actualKg / plannedKg).clamp(0, 2).toDouble();

  ApplicationRecord copyWith({
    double? actualKg,
    DateTime? date,
    String? notes,
    List<RecordEdit>? edits,
  }) =>
      ApplicationRecord(
        id: id,
        ownerId: ownerId,
        scheduleEntryId: scheduleEntryId,
        plotId: plotId,
        plotName: plotName,
        cropName: cropName,
        productId: productId,
        productName: productName,
        productLabel: productLabel,
        stageName: stageName,
        plannedKg: plannedKg,
        actualKg: actualKg ?? this.actualKg,
        date: date ?? this.date,
        createdAt: createdAt,
        isDemo: isDemo,
        notes: notes ?? this.notes,
        edits: edits ?? this.edits,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'scheduleEntryId': scheduleEntryId,
        'plotId': plotId,
        'plotName': plotName,
        'cropName': cropName,
        'productId': productId,
        'productName': productName,
        'productLabel': productLabel,
        'stageName': stageName,
        'plannedKg': plannedKg,
        'actualKg': actualKg,
        'date': date.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'isDemo': isDemo,
        'notes': notes,
        'edits': edits.map((e) => e.toJson()).toList(),
      };

  factory ApplicationRecord.fromJson(Map<String, dynamic> json) => ApplicationRecord(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String? ?? 'local',
        scheduleEntryId: json['scheduleEntryId'] as String?,
        plotId: json['plotId'] as String? ?? '',
        plotName: json['plotName'] as String? ?? '',
        cropName: json['cropName'] as String? ?? '',
        productId: json['productId'] as String? ?? '',
        productName: json['productName'] as String? ?? '',
        productLabel: json['productLabel'] as String? ?? '',
        stageName: json['stageName'] as String? ?? '',
        plannedKg: (json['plannedKg'] as num?)?.toDouble() ?? 0,
        actualKg: (json['actualKg'] as num?)?.toDouble() ?? 0,
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime(2026),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2026),
        isDemo: json['isDemo'] as bool? ?? false,
        notes: json['notes'] as String? ?? '',
        edits: ((json['edits'] as List?) ?? [])
            .map((e) => RecordEdit.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );
}

class SeasonRecord {
  const SeasonRecord({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.plotId,
    required this.plotName,
    required this.cropName,
    required this.harvestQuantity,
    required this.yieldUnit,
    required this.isDemo,
    required this.createdAt,
    this.plantingDate,
    this.harvestDate,
    this.plannedSpend,
    this.actualSpend,
    this.observations = '',
  });

  final String id;
  final String ownerId;
  final String name;
  final String plotId;
  final String plotName;
  final String cropName;
  final DateTime? plantingDate;
  final DateTime? harvestDate;
  final double harvestQuantity;
  final String yieldUnit;
  final double? plannedSpend;
  final double? actualSpend;
  final String observations;
  final bool isDemo;
  final DateTime createdAt;

  SeasonRecord copyWith({
    String? name,
    double? harvestQuantity,
    String? yieldUnit,
    double? plannedSpend,
    double? actualSpend,
    String? observations,
    DateTime? plantingDate,
    DateTime? harvestDate,
  }) =>
      SeasonRecord(
        id: id,
        ownerId: ownerId,
        name: name ?? this.name,
        plotId: plotId,
        plotName: plotName,
        cropName: cropName,
        plantingDate: plantingDate ?? this.plantingDate,
        harvestDate: harvestDate ?? this.harvestDate,
        harvestQuantity: harvestQuantity ?? this.harvestQuantity,
        yieldUnit: yieldUnit ?? this.yieldUnit,
        plannedSpend: plannedSpend ?? this.plannedSpend,
        actualSpend: actualSpend ?? this.actualSpend,
        observations: observations ?? this.observations,
        isDemo: isDemo,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'name': name,
        'plotId': plotId,
        'plotName': plotName,
        'cropName': cropName,
        'plantingDate': plantingDate?.toIso8601String(),
        'harvestDate': harvestDate?.toIso8601String(),
        'harvestQuantity': harvestQuantity,
        'yieldUnit': yieldUnit,
        'plannedSpend': plannedSpend,
        'actualSpend': actualSpend,
        'observations': observations,
        'isDemo': isDemo,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SeasonRecord.fromJson(Map<String, dynamic> json) => SeasonRecord(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String? ?? 'local',
        name: json['name'] as String? ?? '',
        plotId: json['plotId'] as String? ?? '',
        plotName: json['plotName'] as String? ?? '',
        cropName: json['cropName'] as String? ?? '',
        plantingDate: DateTime.tryParse(json['plantingDate'] as String? ?? ''),
        harvestDate: DateTime.tryParse(json['harvestDate'] as String? ?? ''),
        harvestQuantity: (json['harvestQuantity'] as num?)?.toDouble() ?? 0,
        yieldUnit: json['yieldUnit'] as String? ?? 'kg',
        plannedSpend: (json['plannedSpend'] as num?)?.toDouble(),
        actualSpend: (json['actualSpend'] as num?)?.toDouble(),
        observations: json['observations'] as String? ?? '',
        isDemo: json['isDemo'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2026),
      );
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.mode,
    required this.createdAt,
    this.passwordHash = '',
    this.salt = '',
  });

  final String id;
  final String name;
  final String email;
  final SessionMode mode;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'F';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  AppUser copyWith({String? name, String? email, String? passwordHash, String? salt, SessionMode? mode}) =>
      AppUser(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        mode: mode ?? this.mode,
        passwordHash: passwordHash ?? this.passwordHash,
        salt: salt ?? this.salt,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'mode': mode.name,
        'passwordHash': passwordHash,
        'salt': salt,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        mode: SessionMode.values.asNameMap()[json['mode']] ?? SessionMode.guest,
        passwordHash: json['passwordHash'] as String? ?? '',
        salt: json['salt'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2026),
      );
}

class UserSettings {
  const UserSettings({
    this.areaUnit = AreaUnit.hectares,
    this.weightUnit = WeightUnit.kilograms,
    this.currency = Currency.rwf,
    this.language = 'en',
    this.remindersEnabled = true,
    this.textScale = 1.0,
    this.seenOnboarding = false,
  });

  final AreaUnit areaUnit;
  final WeightUnit weightUnit;
  final Currency currency;
  final String language;
  final bool remindersEnabled;
  final double textScale;
  final bool seenOnboarding;

  UserSettings copyWith({
    AreaUnit? areaUnit,
    WeightUnit? weightUnit,
    Currency? currency,
    String? language,
    bool? remindersEnabled,
    double? textScale,
    bool? seenOnboarding,
  }) =>
      UserSettings(
        areaUnit: areaUnit ?? this.areaUnit,
        weightUnit: weightUnit ?? this.weightUnit,
        currency: currency ?? this.currency,
        language: language ?? this.language,
        remindersEnabled: remindersEnabled ?? this.remindersEnabled,
        textScale: textScale ?? this.textScale,
        seenOnboarding: seenOnboarding ?? this.seenOnboarding,
      );

  Map<String, dynamic> toJson() => {
        'areaUnit': areaUnit.name,
        'weightUnit': weightUnit.name,
        'currency': currency.name,
        'language': language,
        'remindersEnabled': remindersEnabled,
        'textScale': textScale,
        'seenOnboarding': seenOnboarding,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
        areaUnit: AreaUnit.values.asNameMap()[json['areaUnit']] ?? AreaUnit.hectares,
        weightUnit: WeightUnit.values.asNameMap()[json['weightUnit']] ?? WeightUnit.kilograms,
        currency: Currency.values.asNameMap()[json['currency']] ?? Currency.rwf,
        language: json['language'] as String? ?? 'en',
        remindersEnabled: json['remindersEnabled'] as bool? ?? true,
        textScale: (json['textScale'] as num?)?.toDouble() ?? 1.0,
        seenOnboarding: json['seenOnboarding'] as bool? ?? false,
      );
}

class CropIcons {
  static const Map<String, IconData> data = {
    'grain': Icons.grain,
    'circle': Icons.circle,
    'spa': Icons.spa,
    'scatter_plot': Icons.scatter_plot,
    'water_drop': Icons.water_drop,
    'eco': Icons.eco,
    'grass': Icons.grass,
    'yard': Icons.yard,
    'local_florist': Icons.local_florist,
    'park': Icons.park,
  };
}

extension CropVisual on Crop {
  IconData get icon => CropIcons.data[iconKey] ?? Icons.spa;
}
