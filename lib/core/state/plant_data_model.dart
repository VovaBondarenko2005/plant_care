import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/plant.dart';
import '../models/care_entry.dart';

/// Навчальне сховище у пам'яті (Lab 5): без Firestore та без локальної БД.
class PlantDataModel extends ChangeNotifier {
  StreamSubscription<User?>? _userSubscription;
  String? _ownerUid;
  int _sessionVersion = 0;

  PlantDataModel() {
    // Стан навчальних даних окремий для кожного сеансу користувача.
    _userSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (_ownerUid == user?.uid) return;
      _ownerUid = user?.uid;
      _sessionVersion++;
      _plants.clear();
      _entries.clear();
      searchQuery = '';
      journalPlantId = 'all';
      journalType = 'Усі';
      if (user == null) {
        isLoading = false;
        notifyListeners();
      } else {
        loadDemo();
      }
    });
  }

  final List<Plant> _plants = [];
  final List<CareEntry> _entries = [];
  bool isLoading = true;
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
      final correctType = journalType == 'Усі' || entry.type == journalType;
      final correctPlant =
          journalPlantId == 'all' || entry.plantId == journalPlantId;
      return correctType && correctPlant;
    }).toList();
    result.sort((a, b) => b.performedAt.compareTo(a.performedAt));
    return result;
  }

  void setSearch(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void setPlantSort(String value) {
    plantSort = value;
    notifyListeners();
  }

  void setJournalType(String value) {
    journalType = value;
    notifyListeners();
  }

  void setJournalPlant(String value) {
    journalPlantId = value;
    notifyListeners();
  }

  Future<void> loadDemo() async {
    final version = _sessionVersion;
    isLoading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (version != _sessionVersion) return;
    final now = DateTime.now();
    _plants
      ..clear()
      ..addAll([
        Plant(
          id: 'p1',
          name: 'Монстера',
          species: 'Monstera deliciosa',
          addedAt: now.subtract(const Duration(days: 20)),
          watering: 'Раз на 7 днів',
          light: 'Яскраве розсіяне',
          notes: 'Не залишати воду в піддоні.',
        ),
        Plant(
          id: 'p2',
          name: 'Фікус',
          species: 'Ficus elastica',
          addedAt: now.subtract(const Duration(days: 12)),
          watering: 'Раз на 6–8 днів',
          light: 'Розсіяне',
          notes: 'Оберігати від протягів.',
        ),
        Plant(
          id: 'p3',
          name: 'Кактус',
          species: 'Cactaceae',
          addedAt: now.subtract(const Duration(days: 8)),
          watering: 'Раз на 14–21 день',
          light: 'Сонячне',
          humidity: 'Низька',
        ),
        Plant(
          id: 'p4',
          name: 'Сансевієрія',
          species: 'Dracaena trifasciata',
          addedAt: now.subtract(const Duration(days: 3)),
          watering: 'Раз на 10–14 днів',
          light: 'Розсіяне або півтінь',
        ),
      ]);
    _entries
      ..clear()
      ..addAll([
        CareEntry(
          id: 'c1',
          plantId: 'p1',
          type: 'Полив',
          performedAt: now.subtract(const Duration(days: 1)),
          notes: 'Полито зранку',
        ),
        CareEntry(
          id: 'c2',
          plantId: 'p2',
          type: 'Підживлення',
          performedAt: now.subtract(const Duration(days: 4)),
          notes: 'Половинна доза',
        ),
        CareEntry(
          id: 'c3',
          plantId: 'p3',
          type: 'Пересадка',
          performedAt: now.subtract(const Duration(days: 12)),
        ),
      ]);
    isLoading = false;
    notifyListeners();
  }

  void addPlant(Plant plant) {
    _plants.add(plant);
    notifyListeners();
  }

  void updatePlant(Plant plant) {
    final index = _plants.indexWhere((p) => p.id == plant.id);
    if (index < 0) return;
    _plants[index] = plant;
    notifyListeners();
  }

  void deletePlant(String id) {
    _plants.removeWhere((p) => p.id == id);
    // У цьому навчальному макеті пов'язані процедури видаляються разом із рослиною.
    _entries.removeWhere((entry) => entry.plantId == id);
    if (journalPlantId == id) journalPlantId = 'all';
    notifyListeners();
  }

  void addEntry(CareEntry entry) {
    _entries.add(entry);
    notifyListeners();
  }

  void updateEntry(CareEntry entry) {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index < 0) return;
    _entries[index] = entry;
    notifyListeners();
  }

  void deleteEntry(String id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
