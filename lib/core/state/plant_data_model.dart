import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/plant.dart';
import '../models/care_entry.dart';
import '../repositories/plant_repository.dart';
import '../repositories/care_entry_repository.dart';

/// Shared state backed by real-time Firestore snapshots (Lab 6).
class PlantDataModel extends ChangeNotifier {
  final PlantRepository _plantRepository;
  final CareEntryRepository _entryRepository;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<Plant>>? _plantsSubscription;
  StreamSubscription<List<CareEntry>>? _entriesSubscription;
  String? _uid;
  int _generation = 0;
  bool _plantsReceived = false;
  bool _entriesReceived = false;
  bool _disposed = false;

  PlantDataModel({
    PlantRepository? plantRepository,
    CareEntryRepository? careEntryRepository,
  }) : _plantRepository = plantRepository ?? PlantRepository(),
       _entryRepository = careEntryRepository ?? CareEntryRepository() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      _onAuthChange,
    );
  }

  final List<Plant> _plants = [];
  final List<CareEntry> _entries = [];
  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;
  String searchQuery = '';
  String plantSort = 'name';
  String journalType = 'Усі';
  String journalPlantId = 'all';

  static const careTypes = <String>[
    'Полив',
    'Підживлення',
    'Пересадка',
    'Обрізання',
    'Інше',
  ];

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _onAuthChange(User? user) {
    if (_uid == user?.uid) return;
    _generation++;
    final generation = _generation;
    _plantsSubscription?.cancel();
    _entriesSubscription?.cancel();
    _uid = user?.uid;
    _plants.clear();
    _entries.clear();
    _plantsReceived = false;
    _entriesReceived = false;
    searchQuery = '';
    journalType = 'Усі';
    journalPlantId = 'all';
    errorMessage = null;
    isSaving = false;
    isLoading = user != null;
    _notify();
    if (user == null) return;

    final uid = user.uid;
    _plantsSubscription = _plantRepository.watchPlants(uid).listen((plants) {
      if (_generation != generation) return;
      _plants
        ..clear()
        ..addAll(plants);
      _plantsReceived = true;
      _updateLoading();
    }, onError: (Object error) => _onStreamError(error, generation));

    _entriesSubscription = _entryRepository.watchEntries(uid).listen((entries) {
      if (_generation != generation) return;
      _entries
        ..clear()
        ..addAll(entries);
      _entriesReceived = true;
      _updateLoading();
    }, onError: (Object error) => _onStreamError(error, generation));
  }

  void _updateLoading() {
    isLoading = !(_plantsReceived && _entriesReceived);
    _notify();
  }

  void _onStreamError(Object error, int generation) {
    if (_generation != generation) return;
    errorMessage = 'Помилка завантаження Firestore: $error';
    isLoading = false;
    _notify();
  }

  List<Plant> get plants => List.unmodifiable(_plants);
  List<CareEntry> get entries => List.unmodifiable(_entries);

  Plant? plantById(String id) {
    for (final plant in _plants) {
      if (plant.id == id) return plant;
    }
    return null;
  }

  CareEntry? entryById(String id) {
    for (final entry in _entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  List<Plant> get filteredPlants {
    final query = searchQuery.trim().toLowerCase();
    final result = _plants
        .where(
          (plant) =>
              plant.name.toLowerCase().contains(query) ||
              plant.species.toLowerCase().contains(query),
        )
        .toList();
    if (plantSort == 'recent') {
      result.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    } else {
      result.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }
    return result;
  }

  List<CareEntry> get filteredEntries {
    final result = _entries.where((entry) {
      final matchesType = journalType == 'Усі' || entry.type == journalType;
      final matchesPlant =
          journalPlantId == 'all' || entry.plantId == journalPlantId;
      return matchesType && matchesPlant;
    }).toList();
    result.sort((a, b) => b.performedAt.compareTo(a.performedAt));
    return result;
  }

  void setSearch(String value) {
    searchQuery = value;
    _notify();
  }

  void setPlantSort(String value) {
    plantSort = value;
    _notify();
  }

  void setJournalType(String value) {
    journalType = value;
    _notify();
  }

  void setJournalPlant(String value) {
    journalPlantId = value;
    _notify();
  }

  String newId() =>
      FirebaseFirestore.instance.collection('generated_ids').doc().id;

  String get _currentUid {
    final uid = _uid;
    if (uid == null) throw StateError('Спочатку увійдіть в акаунт');
    return uid;
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (isSaving) throw StateError('Попередня операція ще виконується');
    isSaving = true;
    errorMessage = null;
    _notify();
    try {
      await action();
    } on FirebaseException catch (error) {
      errorMessage = '${error.plugin}: ${error.message ?? error.code}';
      rethrow;
    } catch (error) {
      errorMessage = error.toString();
      rethrow;
    } finally {
      isSaving = false;
      _notify();
    }
  }

  Future<void> addPlant(Plant plant) =>
      _perform(() => _plantRepository.savePlant(_currentUid, plant));

  Future<void> updatePlant(Plant plant) =>
      _perform(() => _plantRepository.savePlant(_currentUid, plant));

  Future<void> deletePlant(String id) => _perform(() async {
    await _plantRepository.deletePlant(_currentUid, id);
    if (journalPlantId == id) journalPlantId = 'all';
  });

  Future<void> addEntry(CareEntry entry) =>
      _perform(() => _entryRepository.saveEntry(_currentUid, entry));

  Future<void> updateEntry(CareEntry entry) =>
      _perform(() => _entryRepository.saveEntry(_currentUid, entry));

  Future<void> deleteEntry(String id) =>
      _perform(() => _entryRepository.deleteEntry(_currentUid, id));

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _authSubscription?.cancel();
    _plantsSubscription?.cancel();
    _entriesSubscription?.cancel();
    super.dispose();
  }
}
