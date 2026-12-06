import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../data/api.dart';
import '../data/models.dart';
import '../data/offline_queue.dart';

/// The farmer's animals, health checks, alerts and reference lists.
class FarmState extends ChangeNotifier {
  final _api = Api.instance;

  List<Animal> animals = [];
  List<CaseSummary> cases = [];
  List<Alert> alerts = [];
  List<Symptom> symptoms = [];
  Map<String, Disease> diseases = {};
  List<PendingCase> pending = [];

  bool loading = false;
  bool loaded = false;
  bool offline = false;
  String? error;

  StreamSubscription<List<ConnectivityResult>>? _connSub;

  void startConnectivityWatch() {
    _connSub ??= Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online && pending.isNotEmpty) syncPending();
    });
  }

  Future<void> refresh() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.animals(),
        _api.cases(),
        _api.alerts(),
        if (symptoms.isEmpty) _api.symptoms(),
        if (diseases.isEmpty) _api.diseases(),
      ]);
      animals = results[0] as List<Animal>;
      cases = results[1] as List<CaseSummary>;
      alerts = results[2] as List<Alert>;
      var i = 3;
      if (symptoms.isEmpty) symptoms = results[i++] as List<Symptom>;
      if (diseases.isEmpty) diseases = {for (final d in results[i] as List<Disease>) d.code: d};
      offline = false;
      loaded = true;
    } on OfflineException {
      offline = true;
    } on ApiException catch (e) {
      error = e.message;
    }
    pending = await OfflineQueue.load();
    loading = false;
    notifyListeners();
  }

  String diseaseName(String code, String lang) => diseases[code]?.name.of(lang) ?? code;

  Animal? animalById(String id) {
    for (final a in animals) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<Animal> saveAnimal({String? id, required Map<String, dynamic> fields, String? photoPath}) async {
    var animal = id == null ? await _api.createAnimal(fields) : await _api.updateAnimal(id, fields);
    if (photoPath != null) animal = await _api.uploadAnimalPhoto(animal.id, photoPath);
    await refresh();
    return animal;
  }

  Future<void> deleteAnimal(String id) async {
    await _api.deleteAnimal(id);
    await refresh();
  }

  Future<void> savePending(PendingCase item) async {
    await OfflineQueue.add(item);
    pending = await OfflineQueue.load();
    notifyListeners();
  }

  /// Returns the number of saved checks that were uploaded.
  Future<int> syncPending() async {
    final count = await OfflineQueue.flush();
    pending = await OfflineQueue.load();
    if (count > 0) {
      await refresh();
    } else {
      notifyListeners();
    }
    return count;
  }

  void clear() {
    animals = [];
    cases = [];
    alerts = [];
    loaded = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }
}
