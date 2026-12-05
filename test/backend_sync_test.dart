import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:harvestiq/data/app_state.dart';
import 'package:harvestiq/models/models.dart';
import 'package:harvestiq/services/backend/cloud_auth.dart';
import 'package:harvestiq/services/backend/cloud_documents.dart';
import 'package:harvestiq/services/backend/cloud_store.dart';
import 'package:harvestiq/services/backend/harvest_backend.dart';

class FakeCloudStore implements CloudStore {
  FakeCloudStore({this.uidProvider});

  final String? Function()? uidProvider;
  final Map<RecordKind, Map<String, Map<String, dynamic>>> records = {
    for (final kind in RecordKind.values) kind: <String, Map<String, dynamic>>{},
  };
  Map<String, dynamic>? profile;
  bool offline = false;
  bool failWrites = false;
  int writeCount = 0;

  @override
  bool get isSignedIn => ownerId != null;

  @override
  String? get ownerId => uidProvider?.call();

  @override
  Future<Map<String, dynamic>?> read(RecordKind kind, String id) async {
    _guard();
    final value = records[kind]![id];
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  @override
  Future<void> write(RecordKind kind, String id, Map<String, dynamic> data) async {
    _guard();
    records[kind]![id] = Map<String, dynamic>.from(data);
    writeCount++;
  }

  @override
  Future<void> delete(RecordKind kind, String id) async {
    _guard();
    records[kind]!.remove(id);
  }

  @override
  Future<List<String>> listIds(RecordKind kind) async {
    _guard();
    return records[kind]!.keys.toList();
  }

  @override
  Future<void> writeUserProfile(Map<String, dynamic> value) async {
    _guard();
    profile = Map<String, dynamic>.from(value);
  }

  @override
  Future<void> deleteAllRecords() async {
    _guard();
    for (final kind in RecordKind.values) {
      records[kind]!.clear();
    }
    profile = null;
  }

  void _guard() {
    if (offline) throw const CloudOfflineException();
    if (failWrites) throw StateError('The cloud database rejected this change.');
  }
}

class FakeCloudAuth implements CloudAuth {
  CloudAuthFailure? failure;
  CloudSession? session;
  String? lastResetEmail;
  String? lastDisplayName;
  String? lastEmailChange;
  int deleteCalls = 0;

  @override
  bool get isAvailable => true;

  @override
  CloudSession? get currentSession => session;

  @override
  Future<CloudSession> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (failure != null) throw failure!;
    session = CloudSession(uid: 'uid-1', email: email.trim().toLowerCase(), displayName: name.trim());
    return session!;
  }

  @override
  Future<CloudSession> signIn({required String email, required String password}) async {
    if (failure != null) throw failure!;
    session = CloudSession(
      uid: 'uid-1',
      email: email.trim().toLowerCase(),
      displayName: 'Aline Uwase',
    );
    return session!;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (failure != null) throw failure!;
    lastResetEmail = email;
  }

  @override
  Future<void> signOut() async {
    session = null;
  }

  @override
  Future<void> updateDisplayName(String name) async {
    if (failure != null) throw failure!;
    lastDisplayName = name;
  }

  @override
  Future<void> updateEmail(String email) async {
    if (failure != null) throw failure!;
    lastEmailChange = email;
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
    if (failure != null) throw failure!;
    session = null;
  }
}

class Harness {
  Harness() {
    store = FakeCloudStore(uidProvider: () => auth.session?.uid);
    auth = FakeCloudAuth();
    state = AppState(
      backend: HarvestBackend.withCloud(auth: auth, store: store),
    );
  }

  late final FakeCloudStore store;
  late final FakeCloudAuth auth;
  late final AppState state;

  Future<void> initialise() async {
    SharedPreferences.setMockInitialValues({});
    await state.initialise();
  }

  Future<void> drain() async {
    for (var attempt = 0; attempt < 20; attempt++) {
      await state.syncNow();
      var guard = 0;
      while (state.syncStatus == SyncStatus.syncing && guard++ < 500) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      if (state.pendingOperationCount == 0) return;
    }
  }

  Plot plot({String name = 'Hill plot', String id = 'plot-1'}) => Plot(
        id: id,
        ownerId: state.user?.id ?? 'guest',
        name: name,
        areaValue: 20,
        areaUnit: AreaUnit.ares,
        soilType: SoilType.loamy,
        isDemo: false,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 2),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('cloud registration adopts guest records and assigns cloud ownership', () async {
    final harness = Harness();
    await harness.initialise();

    await harness.state.continueAsGuest();
    await harness.state.addPlot(harness.plot(name: 'Guest plot'));

    final created = await harness.state.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );

    expect(created, isTrue);
    expect(harness.state.user?.mode, SessionMode.cloudAccount);
    expect(harness.state.plots, hasLength(1));
    expect(harness.state.plots.first.name, 'Guest plot');
    expect(harness.state.plots.first.ownerId, 'uid-1');
    expect(harness.state.pendingOperationCount, greaterThan(0));

    await harness.drain();

    final uploaded = harness.store.records[RecordKind.plot]!['plot-1']!;
    expect(uploaded['ownerUid'], 'uid-1');
    expect(uploaded['name'], 'Guest plot');
    expect(harness.state.pendingOperationCount, 0);
  });

  test('repeated synchronisation does not create duplicate records', () async {
    final harness = Harness();
    await harness.initialise();
    await harness.state.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );
    await harness.state.addPlot(harness.plot());
    await harness.drain();

    final firstPass = await harness.state.migrateToCloud();
    final writesAfterFirstPass = harness.store.writeCount;
    final secondPass = await harness.state.migrateToCloud();

    expect(firstPass, isTrue);
    expect(secondPass, isTrue);
    expect(harness.store.records[RecordKind.plot], hasLength(1));
    expect(harness.store.records[RecordKind.plot]!.keys, ['plot-1']);
    expect(harness.store.writeCount, writesAfterFirstPass);
  });

  test('sync never overwrites a newer copy already in the cloud', () async {
    final harness = Harness();
    await harness.initialise();
    await harness.state.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );
    await harness.store.write(RecordKind.plot, 'plot-1', {
      'id': 'plot-1',
      'name': 'Cloud plot',
      'ownerUid': 'uid-1',
      'clientUpdatedAt': DateTime(2027, 1, 1).toIso8601String(),
    });
    final writesBefore = harness.store.writeCount;

    await harness.state.addPlot(harness.plot());
    await harness.drain();

    expect(harness.store.records[RecordKind.plot]!['plot-1']!['name'], 'Cloud plot');
    expect(harness.store.writeCount, writesBefore);
    expect(harness.state.syncMessage, contains('newer cloud copy'));
    expect(harness.state.plots.first.name, 'Hill plot');
  });

  test('offline changes stay queued and report an offline state', () async {
    final harness = Harness();
    await harness.initialise();
    await harness.state.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );
    harness.store.offline = true;

    await harness.state.addPlot(harness.plot());
    await harness.drain();

    expect(harness.state.plots, hasLength(1));
    expect(harness.state.pendingOperationCount, greaterThan(0));
    expect(harness.state.syncStatus, SyncStatus.offline);
    expect(harness.store.records[RecordKind.plot], isEmpty);

    harness.store.offline = false;
    await harness.drain();
    expect(harness.state.pendingOperationCount, 0);
    expect(harness.store.records[RecordKind.plot], hasLength(1));
  });

  test('invalid records are reported and kept on the device', () async {
    final harness = Harness();
    await harness.initialise();
    await harness.state.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );
    await harness.state.addPlot(harness.plot(name: '', id: 'plot-broken'));

    final migrated = await harness.state.migrateToCloud();

    expect(migrated, isFalse);
    expect(harness.state.plots.any((plot) => plot.id == 'plot-broken'), isTrue);
    expect(harness.store.records[RecordKind.plot]!.containsKey('plot-broken'), isFalse);
    expect(harness.state.migrationMessage, contains('could not be sent'));
  });

  test('a failed cloud write keeps the local record', () async {
    final harness = Harness();
    await harness.initialise();
    await harness.state.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );
    harness.store.failWrites = true;

    await harness.state.addPlot(harness.plot());
    await harness.drain();

    expect(harness.state.plots, hasLength(1));
    expect(harness.state.pendingOperationCount, greaterThan(0));
    expect(harness.state.syncStatus, SyncStatus.failed);
  });

  test('cloud authentication errors are shown to the farmer', () async {
    final harness = Harness();
    await harness.initialise();
    harness.auth.failure = const CloudAuthFailure(
      'invalid-credential',
      'That email and password combination is not correct.',
    );

    final success = await harness.state.signIn(
      email: 'aline@example.com',
      password: 'wrongpassphrase',
    );

    expect(success, isFalse);
    expect(harness.state.user, isNull);
    expect(harness.state.authError, contains('not correct'));
  });

  test('password reset is sent through the cloud account', () async {
    final harness = Harness();
    await harness.initialise();

    final result = await harness.state.requestPasswordReset('aline@example.com');

    expect(result, PasswordResetResult.sent);
    expect(harness.auth.lastResetEmail, 'aline@example.com');
  });

  test('signing out and back in keeps records belonging to the account', () async {
    final harness = Harness();
    await harness.initialise();
    await harness.state.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );
    await harness.state.addPlot(harness.plot());
    await harness.drain();

    await harness.state.signOut();
    expect(harness.state.user, isNull);

    final signedIn = await harness.state.signIn(
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );

    expect(signedIn, isTrue);
    expect(harness.state.plots, hasLength(1));
    expect(harness.state.plots.first.name, 'Hill plot');
  });

  test('signing back in does not discard queued offline changes', () async {
    final harness = Harness();
    await harness.initialise();
    await harness.state.signUp(
      name: 'Aline Uwase',
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );
    harness.store.offline = true;
    await harness.state.addPlot(harness.plot());
    await harness.drain();
    final queuedBefore = harness.state.pendingOperationCount;
    expect(queuedBefore, greaterThan(0));

    await harness.state.signOut();
    await harness.state.signIn(
      email: 'aline@example.com',
      password: 'strongpassphrase',
    );

    expect(harness.state.pendingOperationCount, queuedBefore);
    expect(harness.state.plots, hasLength(1));
  });

  test('cloud documents carry owner, schema and timestamp metadata', () {
    final plot = Plot(
      id: 'plot-9',
      ownerId: 'local-id',
      name: 'Valley plot',
      areaValue: 1,
      areaUnit: AreaUnit.hectares,
      soilType: SoilType.clay,
      isDemo: false,
      createdAt: DateTime(2026, 2, 1),
      updatedAt: DateTime(2026, 2, 2),
    );

    final document = CloudDocuments.document(RecordKind.plot, plot, 'uid-42');

    expect(document['ownerUid'], 'uid-42');
    expect(document['schemaVersion'], CloudDocuments.schemaVersion);
    expect(document['clientUpdatedAt'], DateTime(2026, 2, 2).toIso8601String());
    expect(CloudDocuments.validate(RecordKind.plot, plot), isNull);
  });
}
