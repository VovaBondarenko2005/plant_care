import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/care_entry.dart';

class CareEntryRepository {
  final FirebaseFirestore _db;
  CareEntryRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _db.collection('users').doc(uid).collection('care_entries');

  Stream<List<CareEntry>> watchEntries(String uid) =>
      _collection(uid).snapshots().map(
        (snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          return CareEntry(
            id: doc.id,
            plantId: (data['plantId'] as String?) ?? '',
            type: (data['type'] as String?) ?? 'Інше',
            performedAt:
                (data['performedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            notes: (data['notes'] as String?) ?? '',
          );
        }).toList(),
      );

  Future<void> saveEntry(String uid, CareEntry entry) =>
      _collection(uid).doc(entry.id).set({
        'plantId': entry.plantId,
        'type': entry.type,
        'performedAt': Timestamp.fromDate(entry.performedAt),
        'notes': entry.notes,
      });

  Future<void> deleteEntry(String uid, String entryId) =>
      _collection(uid).doc(entryId).delete();
}
