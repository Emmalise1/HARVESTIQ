import '../models/models.dart';

class PendingOperation {
  const PendingOperation({required this.type, required this.recordId, required this.at});

  final String type;
  final String recordId;
  final DateTime at;

  Map<String, dynamic> toJson() =>
      {'type': type, 'recordId': recordId, 'at': at.toIso8601String()};

  factory PendingOperation.fromJson(Map<String, dynamic> json) => PendingOperation(
        type: json['type'] as String? ?? '',
        recordId: json['recordId'] as String? ?? '',
        at: DateTime.tryParse(json['at'] as String? ?? '') ?? DateTime(2026),
      );
}

class FarmSnapshot {
  FarmSnapshot({
    List<Plot>? plots,
    List<Crop>? crops,
    List<FertiliserProduct>? products,
    List<CalculationRecord>? calculations,
    List<ScheduleEntry>? scheduleEntries,
    List<ApplicationRecord>? applications,
    List<SeasonRecord>? seasons,
    List<PendingOperation>? pendingOperations,
  })  : plots = plots ?? [],
        crops = crops ?? [],
        products = products ?? [],
        calculations = calculations ?? [],
        scheduleEntries = scheduleEntries ?? [],
        applications = applications ?? [],
        seasons = seasons ?? [],
        pendingOperations = pendingOperations ?? [];

  final List<Plot> plots;
  final List<Crop> crops;
  final List<FertiliserProduct> products;
  final List<CalculationRecord> calculations;
  final List<ScheduleEntry> scheduleEntries;
  final List<ApplicationRecord> applications;
  final List<SeasonRecord> seasons;
  final List<PendingOperation> pendingOperations;

  Map<String, dynamic> toJson() => {
        'plots': plots.map((e) => e.toJson()).toList(),
        'crops': crops.map((e) => e.toJson()).toList(),
        'products': products.map((e) => e.toJson()).toList(),
        'calculations': calculations.map((e) => e.toJson()).toList(),
        'scheduleEntries': scheduleEntries.map((e) => e.toJson()).toList(),
        'applications': applications.map((e) => e.toJson()).toList(),
        'seasons': seasons.map((e) => e.toJson()).toList(),
        'pendingOperations': pendingOperations.map((e) => e.toJson()).toList(),
      };

  factory FarmSnapshot.fromJson(Map<String, dynamic> json) => FarmSnapshot(
        plots: ((json['plots'] as List?) ?? [])
            .map((e) => Plot.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        crops: ((json['crops'] as List?) ?? [])
            .map((e) => Crop.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        products: ((json['products'] as List?) ?? [])
            .map((e) => FertiliserProduct.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        calculations: ((json['calculations'] as List?) ?? [])
            .map((e) => CalculationRecord.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        scheduleEntries: ((json['scheduleEntries'] as List?) ?? [])
            .map((e) => ScheduleEntry.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        applications: ((json['applications'] as List?) ?? [])
            .map((e) => ApplicationRecord.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        seasons: ((json['seasons'] as List?) ?? [])
            .map((e) => SeasonRecord.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        pendingOperations: ((json['pendingOperations'] as List?) ?? [])
            .map((e) => PendingOperation.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );
}
