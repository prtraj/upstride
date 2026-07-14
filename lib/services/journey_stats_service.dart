import 'package:squash_journey/data/repositories/match_repository.dart';
import 'package:squash_journey/data/repositories/training_feedback_repository.dart';
import 'package:squash_journey/models/champion_level.dart';
import 'package:squash_journey/models/match_result.dart';
import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/services/app_data_service.dart';

class JourneyStats {
  final int totalRewardPoints;

  /// All match wins across every category.
  final int matchWins;

  final int practiceWins;
  final int schoolWins;
  final int localWins;
  final int srfiWins;
  final int totalMatches;

  final int currentLevelIndex;
  final ChampionLevel currentLevel;

  final int currentLevelPoints;

  /// Practice wins remaining after completed levels have consumed their goals.
  final int currentLevelMatchWins;

  final int targetPoints;
  final int targetMatchWins;

  final int pendingCarryOverPoints;
  final String tournamentGoal;
  final bool tournamentGoalComplete;

  final List<ChampionLevelProgress> levelProgress;

  const JourneyStats({
    required this.totalRewardPoints,
    required this.matchWins,
    required this.practiceWins,
    required this.schoolWins,
    required this.localWins,
    required this.srfiWins,
    required this.totalMatches,
    required this.currentLevelIndex,
    required this.currentLevel,
    required this.currentLevelPoints,
    required this.currentLevelMatchWins,
    required this.targetPoints,
    required this.targetMatchWins,
    required this.pendingCarryOverPoints,
    required this.tournamentGoal,
    required this.tournamentGoalComplete,
    required this.levelProgress,
  });
}

class JourneyStatsService {
  Future<JourneyStats> getJourneyStats({
    required String childId,
  }) async {
    final feedbacks = await TrainingFeedbackRepository().getFeedbacks(
      childId: childId,
    );

    final matches = await MatchRepository().getMatches(
      childId: childId,
    );

    final latestFeedbackByDay = <String, TrainingFeedback>{};

    for (final feedback in feedbacks) {
      final date = feedback.feedbackDate;
      final dayKey =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';

      final existing = latestFeedbackByDay[dayKey];

      if (existing == null ||
          feedback.feedbackDate.isAfter(existing.feedbackDate)) {
        latestFeedbackByDay[dayKey] = feedback;
      }
    }

    final lifetimePoints = latestFeedbackByDay.values.fold<int>(
      0,
      (sum, feedback) => sum + feedback.rewardPoints,
    );

    int winsFor(MatchType type) {
      return matches
          .where(
            (match) =>
                match.matchType == type &&
                match.isMatchWon,
          )
          .length;
    }

    final practiceWins = winsFor(MatchType.practice);
    final schoolWins = winsFor(MatchType.school);
    final localWins = winsFor(MatchType.local);
    final srfiWins = winsFor(MatchType.srfi);
    final lifetimeWins =
        practiceWins + schoolWins + localWins + srfiWins;

    var remainingPoints = lifetimePoints;

    // Only practice wins are consumed by Champion Journey levels.
    var remainingPracticeWins = practiceWins;
    var currentLevelIndex = 0;

    final levels = AppDataService.championLevels;

    while (currentLevelIndex < levels.length - 1) {
      final level = levels[currentLevelIndex];

      // SRFI stage progression will be wired next from matchStage.
      // Bronze currently has no SRFI goal, so Bronze → Silver remains correct.
      final tournamentGoalComplete =
          level.requiredTournamentGoal == null;

      final levelComplete =
          remainingPoints >= level.requiredPoints &&
          remainingPracticeWins >= level.requiredMatchWins &&
          tournamentGoalComplete;

      if (!levelComplete) break;

      remainingPoints -= level.requiredPoints;
      remainingPracticeWins -= level.requiredMatchWins;
      currentLevelIndex++;
    }

    final currentLevel = levels[currentLevelIndex];

    final visiblePoints = remainingPoints.clamp(
      0,
      currentLevel.requiredPoints,
    );

    final visiblePracticeWins = remainingPracticeWins.clamp(
      0,
      currentLevel.requiredMatchWins,
    );

    final pendingCarryOverPoints =
        remainingPoints > currentLevel.requiredPoints
            ? remainingPoints - currentLevel.requiredPoints
            : 0;

    final currentTournamentGoalComplete =
        currentLevel.requiredTournamentGoal == null;

    final progress = List<ChampionLevelProgress>.generate(
      levels.length,
      (index) {
        final level = levels[index];
        final isAchieved = index < currentLevelIndex;
        final isCurrent = index == currentLevelIndex;
        final isLocked = index > currentLevelIndex;

        final requirements = <JourneyRequirementStatus>[
          JourneyRequirementStatus(
            label: '${level.requiredPoints} Points',
            isCompleted: isAchieved ||
                (isCurrent &&
                    remainingPoints >= level.requiredPoints),
          ),
          JourneyRequirementStatus(
            label:
                '${level.requiredMatchWins} Practice Match Wins',
            isCompleted: isAchieved ||
                (isCurrent &&
                    remainingPracticeWins >=
                        level.requiredMatchWins),
          ),
          if (level.requiredTournamentGoal != null)
            JourneyRequirementStatus(
              label: level.requiredTournamentGoal!,
              isCompleted: isAchieved ||
                  (isCurrent && currentTournamentGoalComplete),
            ),
        ];

        return ChampionLevelProgress(
          level: level,
          requirements: requirements,
          isAchieved: isAchieved,
          isCurrent: isCurrent,
          isLocked: isLocked,
        );
      },
    );

    return JourneyStats(
      totalRewardPoints: lifetimePoints,
      matchWins: lifetimeWins,
      practiceWins: practiceWins,
      schoolWins: schoolWins,
      localWins: localWins,
      srfiWins: srfiWins,
      totalMatches: matches.length,
      currentLevelIndex: currentLevelIndex,
      currentLevel: currentLevel,
      currentLevelPoints: visiblePoints,
      currentLevelMatchWins: visiblePracticeWins,
      targetPoints: currentLevel.requiredPoints,
      targetMatchWins: currentLevel.requiredMatchWins,
      pendingCarryOverPoints: pendingCarryOverPoints,
      tournamentGoal:
          currentLevel.requiredTournamentGoal ??
              'Complete level goals',
      tournamentGoalComplete:
          currentTournamentGoalComplete,
      levelProgress: progress,
    );
  }
}
