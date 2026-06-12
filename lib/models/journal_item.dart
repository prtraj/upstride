enum JournalItemType {
  trainingPlan,
  coachFeedback,
  kidReflection,
  badgeAward,
}

class JournalItem {
  final JournalItemType type;
  final DateTime createdAt;
  final String title;
  final String subtitle;
  final String emoji;

  const JournalItem({
    required this.type,
    required this.createdAt,
    required this.title,
    required this.subtitle,
    required this.emoji,
  });
}