class ChampionLevel {
  final String name;
  final String emoji;
  final int requiredPoints;
  final int requiredMatchWins;
  final String? requiredTournamentGoal;

  const ChampionLevel({
    required this.name,
    required this.emoji,
    required this.requiredPoints,
    required this.requiredMatchWins,
    this.requiredTournamentGoal,
  });
}

class JourneyRequirementStatus {
  final String label;
  final bool isCompleted;

  const JourneyRequirementStatus({
    required this.label,
    required this.isCompleted,
  });
}

class ChampionLevelProgress {
  final ChampionLevel level;
  final List<JourneyRequirementStatus> requirements;
  final bool isAchieved;
  final bool isCurrent;
  final bool isLocked;

  const ChampionLevelProgress({
    required this.level,
    required this.requirements,
    required this.isAchieved,
    required this.isCurrent,
    required this.isLocked,
  });
}