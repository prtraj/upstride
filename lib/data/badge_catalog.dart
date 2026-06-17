class BadgeDefinition {
  final String name;
  final String emoji;
  final String description;

  const BadgeDefinition({
    required this.name,
    required this.emoji,
    required this.description,
  });
}

class BadgeCatalog {
  static const all = [
    BadgeDefinition(
      name: 'Focus Master',
      emoji: '🎯',
      description: 'Stayed focused throughout training.',
    ),
    BadgeDefinition(
      name: 'Recovery Star',
      emoji: '⚡',
      description: 'Excellent recovery back to T.',
    ),
    BadgeDefinition(
      name: 'Hard Worker',
      emoji: '🏋️',
      description: 'Outstanding effort during training.',
    ),
    BadgeDefinition(
      name: 'Match Winner',
      emoji: '🏆',
      description: 'Strong match play performance.',
    ),
    BadgeDefinition(
      name: 'Champion Mindset',
      emoji: '🌟',
      description: 'Positive attitude and coachability.',
    ),
    BadgeDefinition(
      name: 'Streak Star',
      emoji: '☄️',
      description: 'Multiple strong trainings in a row.',
    ),
    BadgeDefinition(
      name: 'Consistency Champion',
      emoji: '🌱',
      description: 'Consistent effort over time.',
    ),
    BadgeDefinition(
      name: 'Effort Star',
      emoji: '⭐',
      description: 'Great effort in today\'s training.',
    ),
  ];
}
