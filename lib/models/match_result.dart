class MatchResult {
  final DateTime matchDate;
  final String opponentName;
  final String matchType; // Practice Match or SRFI
  final String result; // Won or Lost
  final String score;
  final String notes;

  const MatchResult({
    required this.matchDate,
    required this.opponentName,
    required this.matchType,
    required this.result,
    required this.score,
    required this.notes,
  });
}