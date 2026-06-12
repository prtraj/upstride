enum GoalPeriod {
  weekly,
  monthly,
}

class SkillGoal {
  final String skillName;
  final int targetScore;

  const SkillGoal({
    required this.skillName,
    required this.targetScore,
  });
}

class TrainingGoal {
  final GoalPeriod period;
  final DateTime createdAt;
  final List<SkillGoal> skillGoals;
  final int targetMatchWins;
  final int targetTrainingSessions;
  final String coachNotes;

  const TrainingGoal({
    required this.period,
    required this.createdAt,
    required this.skillGoals,
    required this.targetMatchWins,
    required this.targetTrainingSessions,
    required this.coachNotes,
  });
}