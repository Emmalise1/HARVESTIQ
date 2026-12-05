import '../../data/farm_snapshot.dart';
import '../../models/models.dart';
import 'cloud_store.dart';

class CloudDocuments {
  const CloudDocuments._();

  static const int schemaVersion = 1;

  static Map<String, dynamic> document(RecordKind kind, Object record, String ownerUid) {
    final json = Map<String, dynamic>.from(_baseJson(record));
    json['ownerUid'] = ownerUid;
    json['schemaVersion'] = schemaVersion;
    json['clientUpdatedAt'] = updatedAtOf(record)?.toIso8601String();
    return json;
  }

  static Map<String, dynamic> _baseJson(Object record) => switch (record) {
        Plot value => value.toJson(),
        CalculationRecord value => value.toJson(),
        ScheduleEntry value => value.toJson(),
        ApplicationRecord value => value.toJson(),
        SeasonRecord value => value.toJson(),
        FertiliserProduct value => value.toJson(),
        Crop value => value.toJson(),
        _ => throw ArgumentError('Unsupported record type: ${record.runtimeType}'),
      };

  static DateTime? updatedAtOf(Object record) => switch (record) {
        Plot value => value.updatedAt,
        CalculationRecord value => value.createdAt,
        ScheduleEntry value => value.completedAt ?? value.date,
        ApplicationRecord value => value.date,
        SeasonRecord value => value.harvestDate ?? value.createdAt,
        FertiliserProduct value => value.updatedAt,
        Crop value => value.updatedAt,
        _ => null,
      };

  static String? validate(RecordKind kind, Object record) {
    final Map<String, dynamic> json;
    try {
      json = Map<String, dynamic>.from(_baseJson(record));
    } catch (_) {
      return 'Unsupported record type';
    }
    final id = json['id'];
    if (id is! String || id.trim().isEmpty) return 'Record has no stable identifier';
    switch (kind) {
      case RecordKind.plot:
        final name = json['name'];
        if (name is! String || name.trim().isEmpty) return 'Plot has no name';
        final area = json['areaValue'];
        if (area is! num || !area.isFinite || area < 0) return 'Plot area is not a valid number';
      case RecordKind.calculation:
        final crop = json['cropName'];
        if (crop is! String || crop.trim().isEmpty) return 'Calculation has no crop';
        final area = json['areaHectares'];
        if (area is! num || !area.isFinite || area < 0) {
          return 'Calculation area is not a valid number';
        }
      case RecordKind.schedule:
        if (json['date'] is! String) return 'Schedule entry has no planned date';
        final quantity = json['quantityKg'];
        if (quantity is! num || !quantity.isFinite) return 'Schedule quantity is not a valid number';
      case RecordKind.application:
        final plot = json['plotId'];
        if (plot is! String || plot.isEmpty) return 'Application is not linked to a plot';
        final actual = json['actualKg'];
        if (actual is! num || !actual.isFinite || actual < 0) {
          return 'Applied quantity is not a valid number';
        }
      case RecordKind.season:
        final plot = json['plotId'];
        if (plot is! String || plot.isEmpty) return 'Season is not linked to a plot';
        final yieldValue = json['harvestQuantity'];
        if (yieldValue is! num || !yieldValue.isFinite || yieldValue < 0) {
          return 'Season yield is not a valid number';
        }
      case RecordKind.product:
        final name = json['name'];
        if (name is! String || name.trim().isEmpty) return 'Product has no name';
        final bag = json['bag'];
        if (bag is! num || bag <= 0) return 'Product bag size is not a valid number';
      case RecordKind.crop:
        final name = json['name'];
        if (name is! String || name.trim().isEmpty) return 'Crop has no name';
    }
    return null;
  }

  static Object? find(RecordKind kind, String id, FarmSnapshot data) {
    switch (kind) {
      case RecordKind.plot:
        return data.plots.where((value) => value.id == id).firstOrNull;
      case RecordKind.calculation:
        return data.calculations.where((value) => value.id == id).firstOrNull;
      case RecordKind.schedule:
        return data.scheduleEntries.where((value) => value.id == id).firstOrNull;
      case RecordKind.application:
        return data.applications.where((value) => value.id == id).firstOrNull;
      case RecordKind.season:
        return data.seasons.where((value) => value.id == id).firstOrNull;
      case RecordKind.product:
        return data.products.where((value) => value.id == id).firstOrNull;
      case RecordKind.crop:
        return data.crops.where((value) => value.id == id).firstOrNull;
    }
  }

  static List<Object> records(RecordKind kind, FarmSnapshot data) {
    switch (kind) {
      case RecordKind.plot:
        return data.plots;
      case RecordKind.calculation:
        return data.calculations;
      case RecordKind.schedule:
        return data.scheduleEntries;
      case RecordKind.application:
        return data.applications;
      case RecordKind.season:
        return data.seasons;
      case RecordKind.product:
        return data.products;
      case RecordKind.crop:
        return data.crops;
    }
  }

  static bool isDemo(Object record) => switch (record) {
        Plot value => value.isDemo,
        CalculationRecord value => value.isDemo,
        ApplicationRecord value => value.isDemo,
        SeasonRecord value => value.isDemo,
        _ => false,
      };
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
