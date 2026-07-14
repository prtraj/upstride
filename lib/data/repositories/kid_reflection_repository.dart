import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:squash_journey/models/kid_reflection.dart';

class KidReflectionRepository {
  KidReflectionRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _reflectionsRef(
    String childId,
  ) {
    return _firestore
        .collection('children')
        .doc(childId)
        .collection('reflections');
  }

  Future<void> saveReflection({
    required String childId,
    required KidReflection reflection,
  }) async {
    final reflectionId =
        reflection.reflectionDate.millisecondsSinceEpoch.toString();

    await _reflectionsRef(childId).doc(reflectionId).set({
      'reflectionDate': Timestamp.fromDate(
        reflection.reflectionDate,
      ),
      'feeling': reflection.feeling,
      'wentWell': reflection.wentWell,
      'wantsToImprove': reflection.wantsToImprove,
      'note': reflection.note,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<KidReflection>> getReflections({
    required String childId,
  }) async {
    final snapshot = await _reflectionsRef(childId)
        .orderBy('reflectionDate', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return KidReflection(
        reflectionDate:
            (data['reflectionDate'] as Timestamp).toDate(),
        feeling: data['feeling'] ?? '',
        wentWell:
            List<String>.from(data['wentWell'] ?? const []),
        wantsToImprove:
            List<String>.from(data['wantsToImprove'] ?? const []),
        note: data['note'] ?? '',
      );
    }).toList();
  }

  Future<KidReflection?> getLatestReflection({
    required String childId,
  }) async {
    final snapshot = await _reflectionsRef(childId)
        .orderBy('reflectionDate', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final data = snapshot.docs.first.data();

    return KidReflection(
      reflectionDate:
          (data['reflectionDate'] as Timestamp).toDate(),
      feeling: data['feeling'] ?? '',
      wentWell:
          List<String>.from(data['wentWell'] ?? const []),
      wantsToImprove:
          List<String>.from(data['wantsToImprove'] ?? const []),
      note: data['note'] ?? '',
    );
  }
}