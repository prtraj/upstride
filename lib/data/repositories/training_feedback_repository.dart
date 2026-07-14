import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/models/skill_assessment.dart';

class TrainingFeedbackRepository {
  TrainingFeedbackRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _feedbacksRef(
    String childId,
  ) {
    return _firestore
        .collection('children')
        .doc(childId)
        .collection('feedbacks');
  }

  Future<void> saveFeedback({
    required String childId,
    required TrainingFeedback feedback,
  }) async {
    final feedbackId = _feedbackIdForDate(
      feedback.feedbackDate,
    );

    await _firestore.collection('children').doc(childId).set({
      'name': 'Praneetha',
      'sport': 'squash',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _feedbacksRef(childId).doc(feedbackId).set({
      'feedbackDate': Timestamp.fromDate(
        feedback.feedbackDate,
      ),
      'coachName': feedback.coachName,
      'rewardPoints': feedback.rewardPoints,
      'improvedAreas': feedback.improvedAreas,
      'areasToImprove': feedback.areasToImprove,
      'coachComments': feedback.coachComments,
      'badgeName': feedback.badgeName,
      'badgeEmoji': feedback.badgeEmoji,

      'skillAssessment': {
        'footworkMovement':
            feedback.skillAssessment?.footworkMovement,
        'recoveryToT':
            feedback.skillAssessment?.recoveryToT,
        'shortAccuracy':
            feedback.skillAssessment?.shortAccuracy,
        'backhandConsistency':
            feedback.skillAssessment?.backhandConsistency,
        'forehandConsistency':
            feedback.skillAssessment?.forehandConsistency,
        'matchAwareness':
            feedback.skillAssessment?.matchAwareness,
      },

      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<TrainingFeedback>> getFeedbacks({
    required String childId,
  }) async {
    final snapshot = await _feedbacksRef(childId)
        .orderBy('feedbackDate', descending: true)
        .get();

    return snapshot.docs.map(_fromDoc).toList();
  }

  Future<TrainingFeedback?> getLatestFeedback({
    required String childId,
  }) async {
    final snapshot = await _feedbacksRef(childId)
        .orderBy('feedbackDate', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return _fromDoc(snapshot.docs.first);
  }

  TrainingFeedback _fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();

    final assessmentMap =
        data['skillAssessment'] as Map<String, dynamic>?;

    SkillAssessment? assessment;

    if (assessmentMap != null) {
      assessment = SkillAssessment(
        assessedAt:
            (data['feedbackDate'] as Timestamp).toDate(),
        footworkMovement:
            assessmentMap['footworkMovement'] ?? 0,
        recoveryToT:
            assessmentMap['recoveryToT'] ?? 0,
        shortAccuracy:
            assessmentMap['shortAccuracy'] ?? 0,
        backhandConsistency:
            assessmentMap['backhandConsistency'] ?? 0,
        forehandConsistency:
            assessmentMap['forehandConsistency'] ?? 0,
        matchAwareness:
            assessmentMap['matchAwareness'] ?? 0,
      );
    }

    return TrainingFeedback(
      feedbackDate:
          (data['feedbackDate'] as Timestamp).toDate(),
      coachName: data['coachName'] ?? '',
      rewardPoints: data['rewardPoints'] ?? 0,
      improvedAreas:
          List<String>.from(data['improvedAreas'] ?? const []),
      areasToImprove:
          List<String>.from(data['areasToImprove'] ?? const []),
      coachComments: data['coachComments'] ?? '',
      badgeName: data['badgeName'],
      badgeEmoji: data['badgeEmoji'],
      skillAssessment: assessment,
    );
  }

  String _feedbackIdForDate(
    DateTime dateTime,
  ) {
    return dateTime.millisecondsSinceEpoch.toString();
  }
}