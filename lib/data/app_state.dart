import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../engine/calculation_engine.dart';
import '../engine/explanation_engine.dart';
import '../engine/schedule_planner.dart';
import '../models/models.dart';
import 'seed_data.dart';

enum SyncStatus { idle, notConfigured, syncing, synced, failed }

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

class SyncReport {
  const SyncReport({required this.status, required this.message});

  final SyncStatus status;
  final String message;
}

abstract class SyncService {
  bool get isConfigured;

  Future<SyncReport> push({
    required List<PendingOperation> operations,
    required Map<String, dynamic> snapshot,
  });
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

class AppState extends ChangeNotifier {
  AppState({SyncService? syncService}) : _syncService = syncService ?? const LocalOnlySyncService();

  static const String _sessionKey = 'harvestiq.session.v1';
  static const String _accountsKey = 'harvestiq.accounts.v1';
  static const String _settingsKey = 'harvestiq.settings.v1';
  static const String _dataPrefix = 'harvestiq.data.v1.';

  final SyncService _syncService;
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
  String? _authError;

  AppUser? get user => _user;
  UserSettings get settings => _settings;
  bool get ready => _ready;
  bool get hasAccount => _user != null;
  SyncStatus get syncStatus => _syncStatus;
  String get syncMessage => _syncMessage;
  String? get authError => _authError;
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
    _user = null;
    _data = FarmSnapshot();
    _demoSeeded = false;
    await _preferences?.remove(_sessionKey);
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    final id = _user?.id;
    if (id != null) {
      _accounts.removeWhere((account) => account.id == id);
      await _preferences?.remove('$_dataPrefix$id');
    }
    await signOut();
  }

  Future<void> updateSettings(UserSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _persistAll();
  }

  Future<void> updateProfile({required String name, required String email}) async {
    if (_user == null) return;
    final updated = _user!.copyWith(name: name.trim(), email: email.trim().toLowerCase());
    final index = _accounts.indexWhere((account) => account.id == updated.id);
    if (index >= 0) _accounts[index] = updated;
    _user = updated;
    notifyListeners();
    await _persistAll();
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
    await _mutate('saveCalculation', calculation.id, () {
      _data.calculations.add(calculation);
      if (createSchedule) {
        _data.scheduleEntries
            .removeWhere((entry) => entry.calculationId == calculation.id);
        _data.scheduleEntries.addAll(scheduleFor(calculation));
      }
    });
  }

  Future<void> deleteCalculation(String id) async {
    await _mutate('deleteCalculation', id, () {
      _data.calculations.removeWhere((calculation) => calculation.id == id);
      _data.scheduleEntries.removeWhere((entry) => entry.calculationId == id);
    });
  }

  Future<void> addPlot(Plot plot) async {
    await _mutate('addPlot', plot.id, () => _data.plots.add(plot));
  }

  Future<void> updatePlot(Plot plot) async {
    await _mutate('updatePlot', plot.id, () {
      final index = _data.plots.indexWhere((existing) => existing.id == plot.id);
      if (index >= 0) _data.plots[index] = plot;
    });
  }

  Future<void> setPlotArchived(String id, bool archived) async {
    await _mutate('archivePlot', id, () {
      final index = _data.plots.indexWhere((plot) => plot.id == id);
      if (index >= 0) _data.plots[index] = _data.plots[index].copyWith(archived: archived);
    });
  }

  Future<void> deletePlot(String id) async {
    await _mutate('deletePlot', id, () {
      _data.plots.removeWhere((plot) => plot.id == id);
      _data.scheduleEntries.removeWhere((entry) => entry.plotId == id);
    });
  }

  Future<void> saveProduct(FertiliserProduct product) async {
    await _mutate('saveProduct', product.id, () {
      final index = _data.products.indexWhere((existing) => existing.id == product.id);
      if (index >= 0) {
        _data.products[index] = product;
      } else {
        _data.products.add(product);
      }
    });
  }

  Future<void> deleteProduct(String id) async {
    await _mutate('deleteProduct', id, () {
      _data.products.removeWhere((product) => product.id == id);
    });
  }

  Future<void> deleteCrop(String id) async {
    await _mutate('deleteCrop', id, () {
      _data.crops.removeWhere((crop) => crop.id == id);
    });
  }

  Future<void> saveCrop(Crop crop) async {
    await _mutate('saveCrop', crop.id, () {
      final index = _data.crops.indexWhere((existing) => existing.id == crop.id);
      if (index >= 0) {
        _data.crops[index] = crop;
      } else {
        _data.crops.add(crop);
      }
    });
  }

  Future<void> setScheduleStatus(String id, ScheduleStatus status) async {
    await _mutate('setScheduleStatus', id, () {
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
    await _mutate('rescheduleEntry', id, () {
      final index = _data.scheduleEntries.indexWhere((entry) => entry.id == id);
      if (index >= 0) {
        _data.scheduleEntries[index] =
            _data.scheduleEntries[index].copyWith(date: date);
      }
    });
  }

  Future<void> toggleEntryReminder(String id) async {
    await _mutate('toggleEntryReminder', id, () {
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
    await _mutate('recordApplication', record.id, () {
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
    await _mutate('updateApplication', record.id, () {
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
    await _mutate('deleteApplication', id, () {
      _data.applications.removeWhere((record) => record.id == id);
    });
  }

  Future<void> addSeason(SeasonRecord season) async {
    await _mutate('addSeason', season.id, () => _data.seasons.add(season));
  }

  Future<void> updateSeason(SeasonRecord season) async {
    await _mutate('updateSeason', season.id, () {
      final index = _data.seasons.indexWhere((existing) => existing.id == season.id);
      if (index >= 0) _data.seasons[index] = season;
    });
  }

  Future<void> deleteSeason(String id) async {
    await _mutate('deleteSeason', id, () {
      _data.seasons.removeWhere((season) => season.id == id);
    });
  }

  Future<void> resetDemoData() async {
    if (_user?.id != demoOwnerId) return;
    await _mutate('resetDemoData', demoOwnerId, () {
      _data = _seedDemoData();
    });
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
