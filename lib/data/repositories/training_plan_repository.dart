import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:squash_journey/models/training_plan.dart';

class TrainingPlanRepository {
  TrainingPlanRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _trainingPlansRef(String childId) {
    return _firestore
        .collection('children')
        .doc(childId)
        .collection('trainingPlans');
  }

  Future<void> saveTrainingPlan({
    required String childId,
    required TrainingPlan plan,
  }) async {
    final planId = _planIdForDate(plan.trainingDateTime);

    await _firestore.collection('children').doc(childId).set({
      'name': 'Praneetha',
      'sport': 'squash',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _trainingPlansRef(childId).doc(planId).set({
      'trainingDateTime': Timestamp.fromDate(plan.trainingDateTime),
      'durationMinutes': plan.durationMinutes,
      'trainingTheme': plan.trainingTheme,
      'warmups': plan.warmups,
      'drills': plan.drills,
      'matchPlay': plan.matchPlay,
      'fitness': plan.fitness,
      'trainingFocus': plan.trainingFocus,
      'coachNotes': plan.coachNotes,
      'coachName': plan.coachName,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<TrainingPlan>> getTrainingPlans({
    required String childId,
  }) async {
    final snapshot = await _trainingPlansRef(childId)
        .orderBy('trainingDateTime')
        .get();

    return snapshot.docs.map(_fromDoc).toList();
  }

  Future<TrainingPlan?> getTodayTrainingPlan({
    required String childId,
  }) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    final snapshot = await _trainingPlansRef(childId)
        .where(
          'trainingDateTime',
          isGreaterThanOrEqualTo: Timestamp.fromDate(start),
        )
        .where(
          'trainingDateTime',
          isLessThan: Timestamp.fromDate(end),
        )
        .orderBy('trainingDateTime')
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return _fromDoc(snapshot.docs.first);
  }

  TrainingPlan _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    return TrainingPlan(
      trainingDateTime: (data['trainingDateTime'] as Timestamp).toDate(),
      durationMinutes: data['durationMinutes'] ?? 60,
      trainingTheme: data['trainingTheme'] ?? '',
      warmups: List<String>.from(data['warmups'] ?? const []),
      drills: List<String>.from(data['drills'] ?? const []),
      matchPlay: List<String>.from(data['matchPlay'] ?? const []),
      fitness: List<String>.from(data['fitness'] ?? const []),
      trainingFocus: data['trainingFocus'] ?? '',
      coachNotes: data['coachNotes'] ?? '',
      coachName: data['coachName'] ?? 'Coach Suraj',
    );
  }

  String _planIdForDate(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
