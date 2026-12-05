import 'dart:async';

class CloudOfflineException implements Exception {
  const CloudOfflineException();
}

abstract class CloudStore {
  bool get isSignedIn;

  String? get ownerId;

  Future<Map<String, dynamic>?> read(RecordKind kind, String id);

  Future<void> write(RecordKind kind, String id, Map<String, dynamic> data);

  Future<void> delete(RecordKind kind, String id);

  Future<List<String>> listIds(RecordKind kind);

  Future<void> writeUserProfile(Map<String, dynamic> profile);

  Future<void> deleteAllRecords();
}

enum RecordKind {
  plot('plots'),
  calculation('calculations'),
  schedule('schedules'),
  application('applications'),
  season('seasons'),
  product('products'),
  crop('crops');

  const RecordKind(this.collection);

  final String collection;
}

class OperationKind {
  const OperationKind(this.kind, {this.delete = false});

  final RecordKind kind;
  final bool delete;

  static const Map<String, OperationKind> _known = {
    'plot.upsert': OperationKind(RecordKind.plot),
    'plot.delete': OperationKind(RecordKind.plot, delete: true),
    'calculation.upsert': OperationKind(RecordKind.calculation),
    'calculation.delete': OperationKind(RecordKind.calculation, delete: true),
    'schedule.upsert': OperationKind(RecordKind.schedule),
    'schedule.delete': OperationKind(RecordKind.schedule, delete: true),
    'application.upsert': OperationKind(RecordKind.application),
    'application.delete': OperationKind(RecordKind.application, delete: true),
    'season.upsert': OperationKind(RecordKind.season),
    'season.delete': OperationKind(RecordKind.season, delete: true),
    'product.upsert': OperationKind(RecordKind.product),
    'product.delete': OperationKind(RecordKind.product, delete: true),
    'crop.upsert': OperationKind(RecordKind.crop),
    'crop.delete': OperationKind(RecordKind.crop, delete: true),
    'saveCalculation': OperationKind(RecordKind.calculation),
    'deleteCalculation': OperationKind(RecordKind.calculation, delete: true),
    'addPlot': OperationKind(RecordKind.plot),
    'updatePlot': OperationKind(RecordKind.plot),
    'archivePlot': OperationKind(RecordKind.plot),
    'deletePlot': OperationKind(RecordKind.plot, delete: true),
    'saveProduct': OperationKind(RecordKind.product),
    'deleteProduct': OperationKind(RecordKind.product, delete: true),
    'saveCrop': OperationKind(RecordKind.crop),
    'deleteCrop': OperationKind(RecordKind.crop, delete: true),
    'setScheduleStatus': OperationKind(RecordKind.schedule),
    'rescheduleEntry': OperationKind(RecordKind.schedule),
    'toggleEntryReminder': OperationKind(RecordKind.schedule),
    'recordApplication': OperationKind(RecordKind.application),
    'updateApplication': OperationKind(RecordKind.application),
    'deleteApplication': OperationKind(RecordKind.application, delete: true),
    'addSeason': OperationKind(RecordKind.season),
    'updateSeason': OperationKind(RecordKind.season),
    'deleteSeason': OperationKind(RecordKind.season, delete: true),
  };

  static OperationKind? parse(String type) => _known[type];
}
