import '../../data/farm_snapshot.dart';
import 'cloud_documents.dart';
import 'cloud_store.dart';
import 'sync_types.dart';

class CloudSyncService implements SyncService {
  CloudSyncService(this._store);

  final CloudStore _store;

  @override
  bool get isConfigured => _store.isSignedIn;

  @override
  Future<SyncReport> push({
    required List<PendingOperation> operations,
    required Map<String, dynamic> snapshot,
  }) async {
    if (!_store.isSignedIn) return _signedOutReport();
    final data = FarmSnapshot.fromJson(snapshot);
    return _apply(operations, data);
  }

  @override
  Future<SyncReport> migrate({required Map<String, dynamic> snapshot}) async {
    if (!_store.isSignedIn) return _signedOutReport();
    final data = FarmSnapshot.fromJson(snapshot);
    final operations = <PendingOperation>[];
    final now = DateTime.now();
    for (final kind in RecordKind.values) {
      for (final record in CloudDocuments.records(kind, data)) {
        if (CloudDocuments.isDemo(record)) continue;
        final id = CloudDocuments.document(kind, record, _store.ownerId ?? '')['id'];
        if (id is! String || id.isEmpty) continue;
        operations.add(
          PendingOperation(type: '${kind.name}.upsert', recordId: id, at: now),
        );
      }
    }
    if (operations.isEmpty) {
      return const SyncReport(
        status: SyncStatus.synced,
        message: 'There is no farm data on this device to back up yet.',
      );
    }
    return _apply(operations, data, migration: true);
  }

  Future<SyncReport> _apply(
    List<PendingOperation> operations,
    FarmSnapshot data, {
    bool migration = false,
  }) async {
    final ownerUid = _store.ownerId;
    if (ownerUid == null) return _signedOutReport();

    var uploaded = 0;
    var unchanged = 0;
    var skipped = 0;
    var failed = 0;
    var conflicts = 0;
    var offline = false;
    final failures = <String>[];
    final seen = <String>{};

    for (final operation in operations) {
      final kind = OperationKind.parse(operation.type);
      if (kind == null) {
        skipped++;
        continue;
      }
      if (!seen.add('${operation.type}:${operation.recordId}')) continue;

      try {
        if (kind.delete) {
          final existing = await _store.read(kind.kind, operation.recordId);
          if (existing == null) {
            unchanged++;
            continue;
          }
          final remote = DateTime.tryParse(existing['clientUpdatedAt'] as String? ?? '');
          if (remote != null && remote.isAfter(operation.at)) {
            conflicts++;
            continue;
          }
          await _store.delete(kind.kind, operation.recordId);
          uploaded++;
          continue;
        }

        final record = CloudDocuments.find(kind.kind, operation.recordId, data);
        if (record == null) {
          skipped++;
          continue;
        }
        final problem = CloudDocuments.validate(kind.kind, record);
        if (problem != null) {
          failed++;
          failures.add('${kind.kind.name}: $problem');
          continue;
        }
        final document = CloudDocuments.document(kind.kind, record, ownerUid);
        final existing = await _store.read(kind.kind, operation.recordId);
        if (existing != null) {
          final remote = DateTime.tryParse(existing['clientUpdatedAt'] as String? ?? '');
          final local = DateTime.tryParse(document['clientUpdatedAt'] as String? ?? '');
          if (remote != null && local != null) {
            if (remote.isAfter(local)) {
              conflicts++;
              continue;
            }
            if (remote.isAtSameMomentAs(local)) {
              unchanged++;
              continue;
            }
          }
        }
        await _store.write(kind.kind, operation.recordId, document);
        uploaded++;
      } on CloudOfflineException {
        offline = true;
        failed++;
        failures.add('No connection');
      } catch (error) {
        failed++;
        failures.add(error.toString());
      }
    }

    final report = _buildReport(
      uploaded: uploaded,
      unchanged: unchanged,
      skipped: skipped,
      failed: failed,
      conflicts: conflicts,
      offline: offline,
      failures: failures,
      migration: migration,
    );
    return report;
  }

  SyncReport _buildReport({
    required int uploaded,
    required int unchanged,
    required int skipped,
    required int failed,
    required int conflicts,
    required bool offline,
    required List<String> failures,
    required bool migration,
  }) {
    if (uploaded == 0 && failed == 0 && conflicts == 0) {
      return SyncReport(
        status: SyncStatus.synced,
        message: migration
            ? 'Every farm record on this device is already in your cloud account.'
            : 'Everything on this device is already backed up.',
        unchanged: unchanged,
        skipped: skipped,
      );
    }

    final parts = <String>[];
    if (uploaded > 0) {
      parts.add(
        migration
            ? '$uploaded record${uploaded == 1 ? '' : 's'} copied to your cloud account.'
            : '$uploaded change${uploaded == 1 ? '' : 's'} backed up.',
      );
    }
    if (unchanged > 0) parts.add('$unchanged already up to date.');
    if (conflicts > 0) {
      parts.add(
        '$conflicts kept the newer cloud copy instead of overwriting it.',
      );
    }
    if (failed > 0) {
      parts.add('$failed could not be sent and will be retried.');
      final detail = failures.isEmpty ? '' : ' ${failures.first}';
      parts.add(detail.trim());
    }
    if (offline) {
      parts.add('You appear to be offline. Changes stay on this device.');
    }

    return SyncReport(
      status: failed > 0 ? (offline ? SyncStatus.offline : SyncStatus.failed) : SyncStatus.synced,
      message: parts.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim(),
      uploaded: uploaded,
      unchanged: unchanged,
      skipped: skipped,
      failed: failed,
      conflicts: conflicts,
    );
  }

  SyncReport _signedOutReport() => const SyncReport(
        status: SyncStatus.notConfigured,
        message: 'Sign in to a cloud account to back up this device.',
      );
}
