import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/plant.dart';

/// Firestore source of truth for the signed-in user's plants.
class PlantRepository {
  final FirebaseFirestore _db;
  PlantRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _db.collection('users').doc(uid).collection('plants');

  Stream<List<Plant>> watchPlants(String uid) => _collection(uid)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          return Plant(
            id: doc.id,
            name: (data['name'] as String?) ?? '',
            species: (data['species'] as String?) ?? '',
            addedAt:
                (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            notes: (data['notes'] as String?) ?? '',
            photoUrl: (data['photoUrl'] as String?) ?? '',
            watering: (data['watering'] as String?) ?? 'Раз на тиждень',
            light: (data['light'] as String?) ?? 'Розсіяне світло',
            temperature: (data['temperature'] as String?) ?? '18–25 °C',
            humidity: (data['humidity'] as String?) ?? 'Помірна',
          );
        }).toList(),
      );

  Map<String, dynamic> _data(Plant plant) => {
    'name': plant.name,
    'species': plant.species,
    'addedAt': Timestamp.fromDate(plant.addedAt),
    'notes': plant.notes,
    'photoUrl': plant.photoUrl,
    'watering': plant.watering,
    'light': plant.light,
    'temperature': plant.temperature,
    'humidity': plant.humidity,
  };

  Future<void> savePlant(String uid, Plant plant) =>
      _collection(uid).doc(plant.id).set(_data(plant));

  /// Deletes this plant and its related care entries in one write batch.
  /// A batch supports up to 500 operations; adequate for this lab's data.
  Future<void> deletePlant(String uid, String plantId) async {
    final related = await _db
        .collection('users')
        .doc(uid)
        .collection('care_entries')
        .where('plantId', isEqualTo: plantId)
        .get();
    if (related.docs.length > 498) {
      throw StateError(
        'Забагато пов’язаних процедур для одного пакетного видалення.',
      );
    }
    final batch = _db.batch();
    for (final doc in related.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_collection(uid).doc(plantId));
    await batch.commit();
  }
}
