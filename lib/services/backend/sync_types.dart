import '../../data/farm_snapshot.dart';

enum SyncStatus { idle, notConfigured, offline, syncing, synced, failed }

class SyncReport {
  const SyncReport({
    required this.status,
    required this.message,
    this.uploaded = 0,
    this.unchanged = 0,
    this.skipped = 0,
    this.failed = 0,
    this.conflicts = 0,
  });

  final SyncStatus status;
  final String message;
  final int uploaded;
  final int unchanged;
  final int skipped;
  final int failed;
  final int conflicts;

  bool get isSuccess => status == SyncStatus.synced;

  int get handled => uploaded + unchanged + skipped + conflicts;
}

abstract class SyncService {
  bool get isConfigured;

  Future<SyncReport> push({
    required List<PendingOperation> operations,
    required Map<String, dynamic> snapshot,
  });

  Future<SyncReport> migrate({required Map<String, dynamic> snapshot});
}

class LocalOnlySyncService implements SyncService {
  const LocalOnlySyncService();

  @override
  bool get isConfigured => false;

  @override
  Future<SyncReport> push({
    required List<PendingOperation> operations,
    required Map<String, dynamic> snapshot,
  }) async {
    return const SyncReport(
      status: SyncStatus.notConfigured,
      message:
          'Your records are stored safely on this device. Cloud backup is not configured for this installation, so nothing was sent anywhere.',
    );
  }

  @override
  Future<SyncReport> migrate({required Map<String, dynamic> snapshot}) async =>
      const SyncReport(
        status: SyncStatus.notConfigured,
        message: 'Cloud backup is not configured for this installation.',
      );
}
