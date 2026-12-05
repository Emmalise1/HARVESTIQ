import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../engine/calculation_engine.dart';
import '../engine/explanation_engine.dart';
import '../engine/schedule_planner.dart';
import '../models/models.dart';
import '../services/backend/cloud_auth.dart';
import '../services/backend/harvest_backend.dart';
import '../services/backend/sync_types.dart';
import 'farm_snapshot.dart';
import 'seed_data.dart';

export 'farm_snapshot.dart';
export '../services/backend/sync_types.dart';

enum PasswordResetResult { sent, localAccountFound, notFound, failed }

class AppState extends ChangeNotifier {
  AppState({SyncService? syncService, HarvestBackend? backend})
      : _backend = backend ?? HarvestBackend.local() {
    _syncService = syncService ?? _backend.sync;
  }

  static const String _sessionKey = 'harvestiq.session.v1';
  static const String _accountsKey = 'harvestiq.accounts.v1';
  static const String _settingsKey = 'harvestiq.settings.v1';
  static const String _dataPrefix = 'harvestiq.data.v1.';
  static const String _migrationPrefix = 'harvestiq.migration.v1.';

  late final SyncService _syncService;
  final HarvestBackend _backend;
  final _uuid = const Uuid();
  final Random _random = Random.secure();

  SharedPreferences? _preferences;
  AppUser? _user;
  UserSettings _settings = const UserSettings();
  List<AppUser> _accounts = [];
  FarmSnapshot _data = FarmSnapshot();
  bool _ready = false;
  bool _demoSeeded = false;
  SyncStatus _syncStatus = SyncStatus.idle;
  String _syncMessage = '';
  String _migrationMessage = '';
  String? _authError;
  String? _cloudError;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;

  AppUser? get user => _user;
  UserSettings get settings => _settings;
  bool get ready => _ready;
  bool get hasAccount => _user != null;
  SyncStatus get syncStatus => _syncStatus;
  String get syncMessage => _syncMessage;
  String get migrationMessage => _migrationMessage;
  String? get authError => _authError;
  String? get cloudError => _cloudError;
  HarvestBackend get backend => _backend;
  bool get cloudAvailable => _backend.cloudAvailable;
  bool get cloudSignedIn => _user?.mode == SessionMode.cloudAccount && _backend.isSignedIn;
  String get cloudDiagnostic => _backend.diagnostic;
  bool get hasMigratedLocalData =>
      _user != null && _preferences?.getString('$_migrationPrefix${_user!.id}') != null;
  List<AppUser> get accounts => List.unmodifiable(_accounts);
  bool get syncConfigured => _syncService.isConfigured;
  int get pendingOperationCount => _data.pendingOperations.length;

  List<Plot> get plots => List.unmodifiable(_data.plots);
  List<Crop> get crops => List.unmodifiable(_data.crops);
  List<FertiliserProduct> get products => List.unmodifiable(_data.products);
  List<CalculationRecord> get calculations => List.unmodifiable(_data.calculations);
  List<ScheduleEntry> get scheduleEntries => List.unmodifiable(_data.scheduleEntries);
  List<ApplicationRecord> get applications => List.unmodifiable(_data.applications);
  List<SeasonRecord> get seasons => List.unmodifiable(_data.seasons);

  List<Plot> get activePlots =>
      _data.plots.where((plot) => !plot.archived).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  double get totalAreaHectares =>
      activePlots.fold(0, (sum, plot) => sum + plot.areaHectares);

  int get activePlanCount => _data.calculations.map((c) => c.plotId ?? c.id).toSet().length;

  List<ScheduleEntry> get upcomingEntries {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final entries = _data.scheduleEntries
        .where((entry) =>
            entry.status == ScheduleStatus.planned && !entry.date.isBefore(startOfDay))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return entries;
  }

  List<ScheduleEntry> get overdueEntries {
    final entries =
        _data.scheduleEntries.where((entry) => entry.overdue).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return entries;
  }

  List<ScheduleEntry> get completedEntries {
    final entries = _data.scheduleEntries
        .where((entry) => entry.status == ScheduleStatus.completed)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  List<CalculationRecord> get recentCalculations {
    final entries = _data.calculations.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  List<ApplicationRecord> get applicationHistory {
    final entries = _data.applications.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  List<SeasonRecord> get seasonHistory {
    final entries = _data.seasons.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  Future<void> initialise() async {
    _preferences = await SharedPreferences.getInstance();
    _accounts = ((_preferences!.getString(_accountsKey) == null
            ? null
            : jsonDecode(_preferences!.getString(_accountsKey)!) as List?) ??
        [])
        .map((e) => AppUser.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    final settingsJson = _preferences!.getString(_settingsKey);
    if (settingsJson != null) {
      _settings = UserSettings.fromJson(jsonDecode(settingsJson) as Map<String, dynamic>);
    }
    final cloudSession = _backend.auth.currentSession;
    if (cloudSession != null) {
      _user = _userFromCloud(cloudSession);
      await _loadData(cloudSession.uid);
      _registerConnectivity();
      _ready = true;
      notifyListeners();
      return;
    }
    final sessionJson = _preferences!.getString(_sessionKey);
    if (sessionJson != null) {
      final session = jsonDecode(sessionJson) as Map<String, dynamic>;
      final ownerId = session['ownerId'] as String?;
      if (ownerId != null) {
        final matched = _accounts.where((account) => account.id == ownerId).toList();
        _user ??= matched.isEmpty ? null : matched.first;
        _user ??= AppUser(
          id: ownerId,
          name: session['name'] as String? ?? 'Farmer',
          email: session['email'] as String? ?? '',
          mode: SessionMode.values.asNameMap()[session['mode']] ?? SessionMode.guest,
          createdAt: DateTime.now(),
        );
        await _loadData(ownerId);
      }
    }
    _registerConnectivity();
    _ready = true;
    notifyListeners();
  }

  Future<void> _loadData(String ownerId) async {
    final raw = _preferences!.getString('$_dataPrefix$ownerId');
    if (raw == null) {
      _data = ownerId == demoOwnerId ? _seedDemoData() : FarmSnapshot();
      await _writeData(ownerId);
      return;
    }
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _data = FarmSnapshot.fromJson(decoded);
    if (ownerId == demoOwnerId && !_containsDemoSeed) {
      _mergeDemoSeed();
      await _writeData(ownerId);
    }
  }

  bool get _containsDemoSeed => _data.plots.any((plot) => plot.isDemo);

  FarmSnapshot _seedDemoData() {
    final crops = SeedData.crops();
    final products = SeedData.products();
    final plots = SeedData.plots();
    final bundle = SeedData.demoRecords(crops: crops, products: products, plots: plots);
    return FarmSnapshot(
      plots: plots,
      crops: crops,
      products: products,
      calculations: bundle.calculations,
      scheduleEntries: bundle.scheduleEntries,
      applications: bundle.applications,
      seasons: bundle.seasons,
    );
  }

  void _mergeDemoSeed() {
    final crops = SeedData.crops();
    for (final crop in crops) {
      if (!_data.crops.any((existing) => existing.id == crop.id)) _data.crops.add(crop);
    }
    final products = SeedData.products();
    for (final product in products) {
      if (!_data.products.any((existing) => existing.id == product.id)) {
        _data.products.add(product);
      }
    }
    final plots = SeedData.plots();
    for (final plot in plots) {
      if (!_data.plots.any((existing) => existing.id == plot.id)) _data.plots.add(plot);
    }
    if (_data.calculations.isEmpty && _data.plots.isNotEmpty) {
      final bundle = SeedData.demoRecords(
        crops: _data.crops,
        products: _data.products,
        plots: _data.plots,
      );
      _data.calculations.addAll(bundle.calculations);
      _data.scheduleEntries.addAll(bundle.scheduleEntries);
      _data.applications.addAll(bundle.applications);
      _data.seasons.addAll(bundle.seasons);
    }
  }

  Future<void> _writeData(String ownerId) async {
    await _preferences?.setString(
      '$_dataPrefix$ownerId',
      jsonEncode(_data.toJson()),
    );
  }

  Future<void> _persistAll() async {
    await _preferences?.setString(
      _accountsKey,
      jsonEncode(_accounts.map((account) => account.toJson()).toList()),
    );
    await _preferences?.setString(_settingsKey, jsonEncode(_settings.toJson()));
    if (_user != null) {
      await _preferences?.setString(
        _sessionKey,
        jsonEncode({
          'ownerId': _user!.id,
          'name': _user!.name,
          'email': _user!.email,
          'mode': _user!.mode.name,
        }),
      );
      await _writeData(_user!.id);
    }
  }

  void _record(String type, String recordId) {
    _data.pendingOperations.removeWhere(
      (operation) => operation.type == type && operation.recordId == recordId,
    );
    _data.pendingOperations.add(
      PendingOperation(type: type, recordId: recordId, at: DateTime.now()),
    );
    if (_data.pendingOperations.length > 200) {
      _data.pendingOperations.removeRange(0, _data.pendingOperations.length - 200);
    }
  }

  Future<void> _mutate(String type, String recordId, void Function() change) async {
    change();
    _record(type, recordId);
    notifyListeners();
    await _persistAll();
    _queueAutoSync();
  }

  void _queueAutoSync() {
    if (!_syncService.isConfigured || _demoSeeded) return;
    if (_data.pendingOperations.isEmpty) return;
    unawaited(syncNow());
  }

  void _registerConnectivity() {
    if (!_backend.cloudAvailable || _connectivity != null) return;
    _connectivity = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((result) => result != ConnectivityResult.none);
      if (online && _syncService.isConfigured && _data.pendingOperations.isNotEmpty) {
        unawaited(syncNow());
      }
    });
  }

  AppUser _userFromCloud(CloudSession session) => AppUser(
        id: session.uid,
        name: session.displayName.trim().isEmpty ? 'Farmer' : session.displayName.trim(),
        email: session.email,
        mode: SessionMode.cloudAccount,
        createdAt: DateTime.now(),
      );

  Future<void> _prepareCloudData(String ownerId, FarmSnapshot? guestData) async {
    final raw = _preferences!.getString('$_dataPrefix$ownerId');
    if (raw != null) {
      _data = FarmSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      await _writeData(ownerId);
      return;
    }
    _data = FarmSnapshot();
    if (guestData != null) _adoptGuestData(guestData, ownerId);
    for (final crop in SeedData.crops()) {
      if (!_data.crops.any((existing) => existing.id == crop.id)) _data.crops.add(crop);
    }
    for (final product in SeedData.products()) {
      if (!_data.products.any((existing) => existing.id == product.id)) {
        _data.products.add(product);
      }
    }
    await _writeData(ownerId);
  }

  void _adoptGuestData(FarmSnapshot guest, String ownerId) {
    for (final plot in guest.plots.where((plot) => !plot.isDemo)) {
      final record = _rekey(plot.toJson(), ownerId, Plot.fromJson);
      _data.plots.add(record);
      _record('plot.upsert', record.id);
    }
    for (final calculation in guest.calculations.where((value) => !value.isDemo)) {
      final record = _rekey(calculation.toJson(), ownerId, CalculationRecord.fromJson);
      _data.calculations.add(record);
      _record('calculation.upsert', record.id);
    }
    for (final entry in guest.scheduleEntries) {
      final record = _rekey(entry.toJson(), ownerId, ScheduleEntry.fromJson);
      _data.scheduleEntries.add(record);
      _record('schedule.upsert', record.id);
    }
    for (final application in guest.applications.where((value) => !value.isDemo)) {
      final record = _rekey(application.toJson(), ownerId, ApplicationRecord.fromJson);
      _data.applications.add(record);
      _record('application.upsert', record.id);
    }
    for (final season in guest.seasons.where((value) => !value.isDemo)) {
      final record = _rekey(season.toJson(), ownerId, SeasonRecord.fromJson);
      _data.seasons.add(record);
      _record('season.upsert', record.id);
    }
    for (final product in guest.products) {
      if (!_data.products.any((existing) => existing.id == product.id)) {
        _data.products.add(_rekey(product.toJson(), ownerId, FertiliserProduct.fromJson));
        _record('product.upsert', product.id);
      }
    }
    for (final crop in guest.crops) {
      if (!_data.crops.any((existing) => existing.id == crop.id)) {
        _data.crops.add(_rekey(crop.toJson(), ownerId, Crop.fromJson));
        _record('crop.upsert', crop.id);
      }
    }
  }

  T _rekey<T>(
    Map<String, dynamic> json,
    String ownerId,
    T Function(Map<String, dynamic>) parse,
  ) {
    final copy = Map<String, dynamic>.from(json)..['ownerId'] = ownerId;
    return parse(copy);
  }

  Future<void> _writeCloudProfile() async {
    final store = _backend.store;
    final user = _user;
    if (store == null || user == null || !store.isSignedIn) return;
    try {
      await store.writeUserProfile({
        'uid': user.id,
        'fullName': user.name,
        'email': user.email,
        'updatedAt': DateTime.now().toIso8601String(),
        'preferences': _settings.toJson(),
      });
    } catch (_) {}
  }

  void clearAuthError() {
    if (_authError != null) {
      _authError = null;
      notifyListeners();
    }
  }

  String _hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt::$password')).toString();

  String _randomSalt() {
    final values = List<int>.generate(16, (_) => _random.nextInt(256));
    return values.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<bool> signUp({required String name, required String email, required String password}) async {
    if (!_backend.cloudAvailable) {
      return _localSignUp(name: name, email: email, password: password);
    }
    final guestData = _user?.mode == SessionMode.guest ? _data : null;
    return _runCloudAuth(
      () => _backend.auth.signUp(name: name, email: email, password: password),
      guestData: guestData,
    );
  }

  Future<bool> _localSignUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalisedEmail = email.trim().toLowerCase();
    if (_accounts.any((account) => account.email == normalisedEmail)) {
      _authError = 'An account already exists for this email address. Sign in instead.';
      notifyListeners();
      return false;
    }
    final salt = _randomSalt();
    final account = AppUser(
      id: _uuid.v4(),
      name: name.trim(),
      email: normalisedEmail,
      mode: SessionMode.localAccount,
      passwordHash: _hashPassword(password, salt),
      salt: salt,
      createdAt: DateTime.now(),
    );
    _accounts.add(account);
    _user = account;
    _authError = null;
    _data = FarmSnapshot(
      crops: SeedData.crops(),
      products: SeedData.products(),
    );
    await _persistAll();
    notifyListeners();
    return true;
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (!_backend.cloudAvailable) {
      return _localSignIn(email: email, password: password);
    }
    final guestData = _user?.mode == SessionMode.guest ? _data : null;
    return _runCloudAuth(
      () => _backend.auth.signIn(email: email, password: password),
      guestData: guestData,
    );
  }

  Future<bool> _runCloudAuth(
    Future<CloudSession> Function() action, {
    required FarmSnapshot? guestData,
  }) async {
    final previousUser = _user;
    final previousData = _data;
    _authError = null;
    _cloudError = null;
    try {
      final session = await action();
      final user = _userFromCloud(session);
      _user = user;
      await _prepareCloudData(user.id, guestData);
      await _writeCloudProfile();
      await _persistAll();
      _registerConnectivity();
      notifyListeners();
      if (_data.pendingOperations.isNotEmpty) unawaited(syncNow());
      return true;
    } on CloudAuthFailure catch (failure) {
      _authError = failure.message;
      _user = previousUser;
      _data = previousData;
      notifyListeners();
      return false;
    } catch (_) {
      _authError = 'We could not reach the cloud service. Check your connection and try again.';
      _user = previousUser;
      _data = previousData;
      notifyListeners();
      return false;
    }
  }

  Future<bool> _localSignIn({required String email, required String password}) async {
    final normalisedEmail = email.trim().toLowerCase();
    final matches = _accounts.where((account) => account.email == normalisedEmail).toList();
    if (matches.isEmpty) {
      _authError = 'We could not find an account for that email address on this device.';
      notifyListeners();
      return false;
    }
    final account = matches.first;
    if (account.passwordHash != _hashPassword(password, account.salt)) {
      _authError = 'That password does not match our records. Please try again.';
      notifyListeners();
      return false;
    }
    _user = account;
    _authError = null;
    await _loadData(account.id);
    notifyListeners();
    return true;
  }

  Future<void> continueAsGuest() async {
    _user = AppUser(
      id: 'guest',
      name: 'Guest farmer',
      email: '',
      mode: SessionMode.guest,
      createdAt: DateTime.now(),
    );
    _authError = null;
    await _loadData('guest');
    notifyListeners();
  }

  Future<void> exploreDemoFarm() async {
    _demoSeeded = true;
    final existing = _accounts.where((account) => account.id == demoOwnerId).firstOrNullSafe();
    final account = existing ??
        AppUser(
          id: demoOwnerId,
          name: 'Demo farm',
          email: 'demo@harvestiq.local',
          mode: SessionMode.demo,
          createdAt: DateTime.now(),
        );
    if (existing == null) _accounts.add(account);
    _user = account;
    _authError = null;
    await _loadData(demoOwnerId);
    notifyListeners();
  }

  bool get isDemoSession => _user?.mode == SessionMode.demo || _demoSeeded;

  Future<void> signOut() async {
    if (_backend.cloudAvailable && _backend.auth.currentSession != null) {
      try {
        await _backend.auth.signOut();
      } on CloudAuthFailure catch (failure) {
        _authError = failure.message;
      }
    }
    _user = null;
    _data = FarmSnapshot();
    _demoSeeded = false;
    _syncStatus = SyncStatus.idle;
    _syncMessage = '';
    await _preferences?.remove(_sessionKey);
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    final id = _user?.id;
    final cloud = _backend.cloudAvailable && _user?.mode == SessionMode.cloudAccount;
    if (cloud) {
      try {
        await _backend.store?.deleteAllRecords();
        await _backend.auth.deleteAccount();
      } on CloudAuthFailure catch (failure) {
        _authError = failure.message;
        notifyListeners();
        return;
      } catch (_) {
        _authError = 'We could not delete the cloud account. Check your connection and try again.';
        notifyListeners();
        return;
      }
    }
    if (id != null) {
      _accounts.removeWhere((account) => account.id == id);
      await _preferences?.remove('$_dataPrefix$id');
      await _preferences?.remove('$_migrationPrefix$id');
    }
    await signOut();
  }

  Future<void> updateSettings(UserSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _persistAll();
    if (cloudSignedIn) unawaited(_writeCloudProfile());
  }

  Future<void> updateProfile({required String name, required String email}) async {
    if (_user == null) return;
    final normalisedEmail = email.trim().toLowerCase();
    final previousName = _user!.name;
    final cloudEmailChange =
        _backend.cloudAvailable && _user!.mode == SessionMode.cloudAccount &&
            normalisedEmail.isNotEmpty &&
            normalisedEmail != _user!.email;
    final updated = _user!.copyWith(
      name: name.trim(),
      email: cloudEmailChange ? _user!.email : normalisedEmail,
    );
    final index = _accounts.indexWhere((account) => account.id == updated.id);
    if (index >= 0) _accounts[index] = updated;
    _user = updated;
    _authError = null;
    _cloudError = null;
    notifyListeners();
    await _persistAll();
    if (!_backend.cloudAvailable || updated.mode != SessionMode.cloudAccount) return;
    try {
      if (name.trim() != previousName) {
        await _backend.auth.updateDisplayName(name.trim());
      }
      if (cloudEmailChange) {
        await _backend.auth.updateEmail(normalisedEmail);
        _cloudError = 'Check your inbox to confirm the new email address.';
      }
      await _writeCloudProfile();
    } on CloudAuthFailure catch (failure) {
      _authError = failure.message;
    } catch (_) {
      _cloudError = 'Your profile was saved on this device but not updated in the cloud yet.';
    }
    notifyListeners();
  }

  Future<PasswordResetResult> requestPasswordReset(String email) async {
    final normalisedEmail = email.trim().toLowerCase();
    _authError = null;
    _cloudError = null;
    if (_backend.cloudAvailable) {
      try {
        await _backend.auth.sendPasswordResetEmail(normalisedEmail);
        notifyListeners();
        return PasswordResetResult.sent;
      } on CloudAuthFailure catch (failure) {
        _authError = failure.message;
        notifyListeners();
        return PasswordResetResult.failed;
      } catch (_) {
        _authError = 'We could not send the reset email. Check your connection and try again.';
        notifyListeners();
        return PasswordResetResult.failed;
      }
    }
    final exists = _accounts.any((account) => account.email == normalisedEmail);
    return exists ? PasswordResetResult.localAccountFound : PasswordResetResult.notFound;
  }

  Future<void> syncNow() async {
    if (!_syncService.isConfigured) {
      _syncStatus = SyncStatus.notConfigured;
      final report = await _syncService.push(
        operations: _data.pendingOperations,
        snapshot: _data.toJson(),
      );
      _syncMessage = report.message;
      notifyListeners();
      return;
    }
    if (_syncStatus == SyncStatus.syncing) return;
    _syncStatus = SyncStatus.syncing;
    notifyListeners();
    final report = await _syncService.push(
      operations: _data.pendingOperations,
      snapshot: _data.toJson(),
    );
    _syncStatus = report.status;
    _syncMessage = report.message;
    if (report.status == SyncStatus.synced) {
      _data.pendingOperations.clear();
      await _persistAll();
    }
    notifyListeners();
  }

  Future<bool> migrateToCloud() async {
    final uid = _user?.id;
    if (!_backend.cloudAvailable || uid == null || _user?.mode != SessionMode.cloudAccount) {
      _migrationMessage = 'Sign in to a cloud account to back up this device.';
      notifyListeners();
      return false;
    }
    if (isDemoSession) {
      _migrationMessage = 'Demonstration records are not uploaded to a real account.';
      notifyListeners();
      return false;
    }
    _syncStatus = SyncStatus.syncing;
    _migrationMessage = '';
    notifyListeners();
    final report = await _syncService.migrate(snapshot: _data.toJson());
    _syncStatus = report.status;
    _syncMessage = report.message;
    _migrationMessage = report.message;
    if (report.failed == 0 && report.status == SyncStatus.synced) {
      _data.pendingOperations.clear();
      await _preferences?.setString(
        '$_migrationPrefix$uid',
        DateTime.now().toIso8601String(),
      );
    }
    await _persistAll();
    notifyListeners();
    return report.failed == 0 && report.status == SyncStatus.synced;
  }

  @override
  void dispose() {
    _connectivity?.cancel();
    super.dispose();
  }

  Plot? plotById(String? id) {
    if (id == null) return null;
    for (final plot in _data.plots) {
      if (plot.id == id) return plot;
    }
    return null;
  }

  Crop? cropById(String? id) {
    if (id == null) return null;
    for (final crop in _data.crops) {
      if (crop.id == id) return crop;
    }
    return null;
  }

  FertiliserProduct? productById(String? id) {
    if (id == null) return null;
    for (final product in _data.products) {
      if (product.id == id) return product;
    }
    return null;
  }

  CalculationRecord? calculationById(String? id) {
    if (id == null) return null;
    for (final calculation in _data.calculations) {
      if (calculation.id == id) return calculation;
    }
    return null;
  }

  List<ScheduleEntry> scheduleForCalculation(String calculationId) => _data.scheduleEntries
      .where((entry) => entry.calculationId == calculationId)
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  List<ScheduleEntry> scheduleForPlot(String plotId) => _data.scheduleEntries
      .where((entry) => entry.plotId == plotId)
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  List<ApplicationRecord> applicationsForPlot(String plotId) => _data.applications
      .where((record) => record.plotId == plotId)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  List<SeasonRecord> seasonsForPlot(String plotId) =>
      _data.seasons.where((record) => record.plotId == plotId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<CalculationRecord> calculationsForPlot(String plotId) =>
      _data.calculations.where((record) => record.plotId == plotId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  double? yieldPerHectare(SeasonRecord season) {
    final plot = plotById(season.plotId);
    if (plot == null || plot.areaHectares <= 0 || season.harvestQuantity <= 0) return null;
    return season.harvestQuantity / plot.areaHectares;
  }

  String yieldUnitLabel(SeasonRecord season) =>
      season.yieldUnit.trim().isEmpty ? 'kg' : season.yieldUnit.trim();

  CalculationRecord buildCalculation({
    required String? plotId,
    required String plotName,
    required double areaHectares,
    required String areaLabel,
    required SoilType soilType,
    required Crop crop,
    required List<FertiliserProduct> products,
    DateTime? plantingDate,
    String notes = '',
    required Currency currency,
    double nitrogenCreditKgPerHa = 0,
  }) {
    final result = CalculationEngine.solve(
      input: CalculationInput(
        areaHectares: areaHectares,
        targetsPerHectare: crop.target,
        products: products,
      ),
    );
    final explanation = ExplanationEngine.paragraphs(
      plotName: plotName,
      areaHectares: areaHectares,
      cropName: crop.name,
      targetsPerHectare: crop.target,
      result: result,
      currency: currency,
      nitrogenCreditKgPerHa: nitrogenCreditKgPerHa,
    ).join('\n\n');

    return CalculationRecord(
      id: _uuid.v4(),
      ownerId: _user?.id ?? 'guest',
      plotId: plotId,
      plotName: plotName,
      areaHectares: areaHectares,
      areaLabel: areaLabel,
      soilType: UnitLabels.soil[soilType] ?? '',
      cropId: crop.id,
      cropName: crop.name,
      targets: crop.target,
      lines: result.lines,
      balances: result.balances,
      totalCost: result.totalCost,
      totalBags: result.totalBags,
      totalRequiredKg: result.totalRequiredKg,
      totalPurchasedKg: result.totalPurchasedKg,
      currency: result.hasMixedCurrencies ? currency : result.dominantCurrency,
      method: CalculationEngine.methodDescription.join(' '),
      explanation: explanation,
      warnings: result.warnings,
      sourceLabel: crop.source,
      provenance: crop.provenance,
      createdAt: DateTime.now(),
      isDemo: false,
      plantingDate: plantingDate,
      notes: notes,
    );
  }

  List<ScheduleEntry> scheduleFor(CalculationRecord calculation) {
    final crop = cropById(calculation.cropId);
    if (crop == null) return const [];
    final result = CalculationResult(
      success: true,
      lines: calculation.lines,
      balances: calculation.balances,
      warnings: const [],
      notes: const [],
    );
    final items = SchedulePlanner.plan(result: result, stages: crop.stages);
    final start = calculation.plotId != null
        ? plotById(calculation.plotId)?.plantingDate
        : calculation.plantingDate;
    final base = start ?? DateTime.now();
    return items.map((item) {
      return ScheduleEntry(
        id: _uuid.v4(),
        ownerId: calculation.ownerId,
        calculationId: calculation.id,
        plotId: calculation.plotId ?? '',
        plotName: calculation.plotName,
        cropName: calculation.cropName,
        productId: item.productId,
        productName: item.productName,
        productLabel: item.productLabel,
        stageKey: item.stageKey,
        stageName: item.stageName,
        date: base.add(Duration(days: item.dayAfterPlanting)),
        quantityKg: item.quantityKg,
        status: ScheduleStatus.planned,
        method: item.method,
        datesEstimated: start == null,
        reminderEnabled: _settings.remindersEnabled,
      );
    }).toList();
  }

  Future<void> saveCalculation(
    CalculationRecord calculation, {
    bool createSchedule = true,
  }) async {
    await _mutate('calculation.upsert', calculation.id, () {
      _data.calculations.add(calculation);
      if (createSchedule) {
        final previous = _data.scheduleEntries
            .where((entry) => entry.calculationId == calculation.id)
            .map((entry) => entry.id)
            .toList();
        for (final entryId in previous) {
          _record('schedule.delete', entryId);
        }
        _data.scheduleEntries
            .removeWhere((entry) => entry.calculationId == calculation.id);
        final entries = scheduleFor(calculation);
        _data.scheduleEntries.addAll(entries);
        for (final entry in entries) {
          _record('schedule.upsert', entry.id);
        }
      }
    });
  }

  Future<void> deleteCalculation(String id) async {
    await _mutate('calculation.delete', id, () {
      _data.calculations.removeWhere((calculation) => calculation.id == id);
      final entries = _data.scheduleEntries
          .where((entry) => entry.calculationId == id)
          .map((entry) => entry.id)
          .toList();
      for (final entryId in entries) {
        _record('schedule.delete', entryId);
      }
      _data.scheduleEntries.removeWhere((entry) => entry.calculationId == id);
    });
  }

  Future<void> addPlot(Plot plot) async {
    await _mutate('plot.upsert', plot.id, () => _data.plots.add(plot));
  }

  Future<void> updatePlot(Plot plot) async {
    await _mutate('plot.upsert', plot.id, () {
      final index = _data.plots.indexWhere((existing) => existing.id == plot.id);
      if (index >= 0) _data.plots[index] = plot;
    });
  }

  Future<void> setPlotArchived(String id, bool archived) async {
    await _mutate('plot.upsert', id, () {
      final index = _data.plots.indexWhere((plot) => plot.id == id);
      if (index >= 0) _data.plots[index] = _data.plots[index].copyWith(archived: archived);
    });
  }

  Future<void> deletePlot(String id) async {
    await _mutate('plot.delete', id, () {
      _data.plots.removeWhere((plot) => plot.id == id);
      final entries = _data.scheduleEntries
          .where((entry) => entry.plotId == id)
          .map((entry) => entry.id)
          .toList();
      for (final entryId in entries) {
        _record('schedule.delete', entryId);
      }
      _data.scheduleEntries.removeWhere((entry) => entry.plotId == id);
    });
  }

  Future<void> saveProduct(FertiliserProduct product) async {
    await _mutate('product.upsert', product.id, () {
      final index = _data.products.indexWhere((existing) => existing.id == product.id);
      if (index >= 0) {
        _data.products[index] = product;
      } else {
        _data.products.add(product);
      }
    });
  }

  Future<void> deleteProduct(String id) async {
    await _mutate('product.delete', id, () {
      _data.products.removeWhere((product) => product.id == id);
    });
  }

  Future<void> deleteCrop(String id) async {
    await _mutate('crop.delete', id, () {
      _data.crops.removeWhere((crop) => crop.id == id);
    });
  }

  Future<void> saveCrop(Crop crop) async {
    await _mutate('crop.upsert', crop.id, () {
      final index = _data.crops.indexWhere((existing) => existing.id == crop.id);
      if (index >= 0) {
        _data.crops[index] = crop;
      } else {
        _data.crops.add(crop);
      }
    });
  }

  Future<void> setScheduleStatus(String id, ScheduleStatus status) async {
    await _mutate('schedule.upsert', id, () {
      final index = _data.scheduleEntries.indexWhere((entry) => entry.id == id);
      if (index >= 0) {
        _data.scheduleEntries[index] = _data.scheduleEntries[index].copyWith(
          status: status,
          completedAt: status == ScheduleStatus.completed ? DateTime.now() : null,
          clearCompleted: status != ScheduleStatus.completed,
        );
      }
    });
  }

  Future<void> rescheduleEntry(String id, DateTime date) async {
    await _mutate('schedule.upsert', id, () {
      final index = _data.scheduleEntries.indexWhere((entry) => entry.id == id);
      if (index >= 0) {
        _data.scheduleEntries[index] =
            _data.scheduleEntries[index].copyWith(date: date);
      }
    });
  }

  Future<void> toggleEntryReminder(String id) async {
    await _mutate('schedule.upsert', id, () {
      final index = _data.scheduleEntries.indexWhere((entry) => entry.id == id);
      if (index >= 0) {
        _data.scheduleEntries[index] = _data.scheduleEntries[index].copyWith(
          reminderEnabled: !_data.scheduleEntries[index].reminderEnabled,
        );
      }
    });
  }

  Future<ApplicationRecord> recordApplication({
    required ScheduleEntry? scheduleEntry,
    required Plot plot,
    required String cropName,
    required FertiliserProduct product,
    required String stageName,
    required double plannedKg,
    required double actualKg,
    required DateTime date,
    String notes = '',
  }) async {
    final record = ApplicationRecord(
      id: _uuid.v4(),
      ownerId: _user?.id ?? 'guest',
      scheduleEntryId: scheduleEntry?.id,
      plotId: plot.id,
      plotName: plot.name,
      cropName: cropName,
      productId: product.id,
      productName: product.name,
      productLabel: product.label,
      stageName: stageName,
      plannedKg: plannedKg,
      actualKg: actualKg,
      date: date,
      createdAt: DateTime.now(),
      isDemo: false,
      notes: notes,
    );
    await _mutate('application.upsert', record.id, () {
      if (scheduleEntry != null) _record('schedule.upsert', scheduleEntry.id);
      _data.applications.add(record);
      if (scheduleEntry != null) {
        final index =
            _data.scheduleEntries.indexWhere((entry) => entry.id == scheduleEntry.id);
        if (index >= 0) {
          _data.scheduleEntries[index] = _data.scheduleEntries[index].copyWith(
            status: ScheduleStatus.completed,
            completedAt: DateTime.now(),
          );
        }
      }
    });
    return record;
  }

  Future<void> updateApplication(ApplicationRecord record) async {
    await _mutate('application.upsert', record.id, () {
      final index = _data.applications.indexWhere((existing) => existing.id == record.id);
      if (index >= 0) {
        final previous = _data.applications[index];
        final edits = List<RecordEdit>.from(previous.edits);
        if (previous.actualKg != record.actualKg) {
          edits.add(RecordEdit(
            at: DateTime.now(),
            field: 'Actual quantity',
            from: '${previous.actualKg} kg',
            to: '${record.actualKg} kg',
          ));
        }
        if (previous.date != record.date) {
          edits.add(RecordEdit(
            at: DateTime.now(),
            field: 'Application date',
            from: previous.date.toIso8601String().substring(0, 10),
            to: record.date.toIso8601String().substring(0, 10),
          ));
        }
        _data.applications[index] = record.copyWith(edits: edits);
      }
    });
  }

  Future<void> deleteApplication(String id) async {
    await _mutate('application.delete', id, () {
      _data.applications.removeWhere((record) => record.id == id);
    });
  }

  Future<void> addSeason(SeasonRecord season) async {
    await _mutate('season.upsert', season.id, () => _data.seasons.add(season));
  }

  Future<void> updateSeason(SeasonRecord season) async {
    await _mutate('season.upsert', season.id, () {
      final index = _data.seasons.indexWhere((existing) => existing.id == season.id);
      if (index >= 0) _data.seasons[index] = season;
    });
  }

  Future<void> deleteSeason(String id) async {
    await _mutate('season.delete', id, () {
      _data.seasons.removeWhere((season) => season.id == id);
    });
  }

  Future<void> resetDemoData() async {
    if (_user?.id != demoOwnerId) return;
    _data = _seedDemoData();
    notifyListeners();
    await _persistAll();
  }

  String newId() => _uuid.v4();
}

extension<T> on Iterable<T> {
  T? firstOrNullSafe() {
    final iterator = this.iterator;
    if (iterator.moveNext()) return iterator.current;
    return null;
  }
}
