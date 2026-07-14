import 'package:squash_journey/models/skill_assessment.dart';

class TrainingFeedback {
  final DateTime feedbackDate;
  final String coachName;
  final int rewardPoints;
  final List<String> improvedAreas;
  final List<String> areasToImprove;
  final String coachComments;
  final String? badgeName;
  final String? badgeEmoji;
  final SkillAssessment? skillAssessment;

  const TrainingFeedback({
    required this.feedbackDate,
    required this.coachName,
    required this.rewardPoints,
    required this.improvedAreas,
    required this.areasToImprove,
    required this.coachComments,
    this.badgeName,
    this.badgeEmoji,
    this.skillAssessment,
  });
}