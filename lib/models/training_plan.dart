class TrainingPlan {
  final DateTime trainingDateTime;
  final int durationMinutes;
  final String trainingTheme;
  final List<String> warmups;
  final List<String> drills;
  final List<String> matchPlay;
  final List<String> fitness;
  final String trainingFocus;
  final String coachName;
  final String coachNotes;

  const TrainingPlan({
    required this.trainingDateTime,
    required this.durationMinutes,
    required this.trainingTheme,
    required this.warmups,
    required this.drills,
    required this.matchPlay,
    required this.fitness,
    required this.trainingFocus,
    required this.coachName,
    required this.coachNotes,
  });
}

class CoachPraise {
  final String coachName;
  final String title;
  final String message;

  const CoachPraise({
    required this.coachName,
    required this.title,
    required this.message,
  });
}

class ChampionProgress {
  final String currentLevel;
  final int points;
  final int targetPoints;
  final int matchWins;
  final int targetMatchWins;
  final String tournamentGoal;

  const ChampionProgress({
    required this.currentLevel,
    required this.points,
    required this.targetPoints,
    required this.matchWins,
    required this.targetMatchWins,
    required this.tournamentGoal,
  });
}