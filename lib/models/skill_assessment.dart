class SkillAssessment {
  final DateTime assessedAt;

  final int footworkMovement;
  final int recoveryToT;
  final int shortAccuracy;
  final int backhandConsistency;
  final int forehandConsistency;
  final int matchAwareness;

  const SkillAssessment({
    required this.assessedAt,
    required this.footworkMovement,
    required this.recoveryToT,
    required this.shortAccuracy,
    required this.backhandConsistency,
    required this.forehandConsistency,
    required this.matchAwareness,
  });
}