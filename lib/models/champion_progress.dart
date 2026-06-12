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