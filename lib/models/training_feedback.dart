class TrainingFeedback {
  final DateTime feedbackDate;
  final String coachName;
  final int rewardPoints;
  final int rating;
  final List<String> improvedAreas;
  final List<String> areasToImprove;
  final String coachComments;
  final String? badgeName;
  final String? badgeEmoji;
  

  const TrainingFeedback({
    required this.feedbackDate,
    required this.coachName,
    required this.rewardPoints,
    required this.rating,
    required this.improvedAreas,
    required this.areasToImprove,
    
    required this.coachComments,
    this.badgeName,
    this.badgeEmoji,
  });
}