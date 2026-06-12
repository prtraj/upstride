import '../models/badge_award.dart';
import '../models/champion_level.dart';
import '../models/journal_item.dart';
import '../models/kid_reflection.dart';
import '../models/match_result.dart';
import '../models/skill_assessment.dart';
import '../models/training_feedback.dart';
import '../models/training_goal.dart';
import '../models/training_plan.dart';

class AppDataService {
  static List<TrainingFeedback> feedbackHistory = [];
  static List<KidReflection> reflectionHistory = [];
  static List<MatchResult> matchResults = [];
  static List<SkillAssessment> skillAssessments = [];

  static final List<TrainingPlan> trainingPlanHistory = [];

  static TrainingGoal? weeklyGoal;
  static TrainingGoal? monthlyGoal;

  static const List<String> squashSkills = [
    'Footwork / Movement',
    'Recovery to T',
    'Short Accuracy',
    'Backhand Consistency',
    'Forehand Consistency',
    'Match Awareness',
  ];

  static List<BadgeAward> badgeHistory = [
    BadgeAward(
      badgeName: 'Focus Master',
      emoji: '🎯',
      awardedBy: 'Coach Suraj',
      awardedDate: DateTime.now().subtract(const Duration(days: 2)),
      reason: 'Excellent focus during drills and match play.',
    ),
  ];

  /// Fallback/default plan used only by create/edit screens before any plan is saved.
  /// Dashboard and history should use todayTrainingPlan/trainingPlanHistory instead.
  static TrainingPlan currentTrainingPlan = TrainingPlan(
    coachName: 'Coach Suraj',
    trainingDateTime: DateTime.now(),
    durationMinutes: 60,
    trainingTheme: 'Movement & Recovery',
    warmups: [
      'Dynamic Stretch',
      'Ghosting',
    ],
    drills: [
      'Recovery to T',
      'Backhand Drives',
    ],
    matchPlay: [
      'Conditioned Game',
    ],
    fitness: [
      'Agility',
    ],
    trainingFocus: 'Quick Recovery',
    coachNotes: 'Focus on quick recovery, low stance and balance.',
  );

  static const List<ChampionLevel> championLevels = [
    ChampionLevel(
      name: 'Bronze Champion',
      emoji: '🥉',
      requiredPoints: 500,
      requiredMatchWins: 3,
    ),
    ChampionLevel(
      name: 'Silver Champion',
      emoji: '🥈',
      requiredPoints: 1200,
      requiredMatchWins: 8,
      requiredTournamentGoal: 'Reach Quarter Finals in 1 SRFI',
    ),
    ChampionLevel(
      name: 'Gold Champion',
      emoji: '🥇',
      requiredPoints: 2500,
      requiredMatchWins: 15,
      requiredTournamentGoal: 'Reach Semi Finals in 1 SRFI',
    ),
    ChampionLevel(
      name: 'Tournament Warrior',
      emoji: '🏆',
      requiredPoints: 4000,
      requiredMatchWins: 25,
      requiredTournamentGoal: 'Reach Finals in 1 SRFI',
    ),
    ChampionLevel(
      name: 'Squash Legend',
      emoji: '👑',
      requiredPoints: 6000,
      requiredMatchWins: 40,
      requiredTournamentGoal: 'Win 1 SRFI Tournament',
    ),
  ];

  static bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool _isSameDay(DateTime a, DateTime b) => isSameDate(a, b);

  static int get totalPoints {
    return feedbackHistory.fold<int>(
      0,
      (sum, feedback) => sum + feedback.rewardPoints,
    );
  }

  static int get matchWins {
    return matchResults.where((m) => m.result == 'Won').length;
  }

  static TrainingFeedback? get latestFeedback {
    if (feedbackHistory.isEmpty) return null;
    return feedbackHistory.last;
  }

  static KidReflection? get latestReflection {
    if (reflectionHistory.isEmpty) return null;
    return reflectionHistory.last;
  }

  static BadgeAward? get latestBadge {
    if (badgeHistory.isEmpty) return null;
    return badgeHistory.last;
  }

  static SkillAssessment? get latestSkillAssessment {
    if (skillAssessments.isEmpty) return null;

    final sorted = [...skillAssessments]
      ..sort((a, b) => b.assessedAt.compareTo(a.assessedAt));

    return sorted.first;
  }

  static bool get hasReachedQuarterFinalsInSrfi {
    // For now static false. Later this comes from match/tournament result BE.
    return false;
  }

  static bool _isTournamentGoalComplete(String? goal) {
    if (goal == null) return true;

    if (goal.contains('Quarter Finals')) {
      return hasReachedQuarterFinalsInSrfi;
    }

    return false;
  }

  static List<ChampionLevelProgress> get championLevelProgress {
    final points = totalPoints;
    final wins = matchWins;

    final progress = championLevels.map((level) {
      final requirements = [
        JourneyRequirementStatus(
          label: '${level.requiredPoints} Points',
          isCompleted: points >= level.requiredPoints,
        ),
        JourneyRequirementStatus(
          label: '${level.requiredMatchWins} Match Play Wins',
          isCompleted: wins >= level.requiredMatchWins,
        ),
        if (level.requiredTournamentGoal != null)
          JourneyRequirementStatus(
            label: level.requiredTournamentGoal!,
            isCompleted: _isTournamentGoalComplete(level.requiredTournamentGoal),
          ),
      ];

      final achieved = requirements.every((r) => r.isCompleted);

      return ChampionLevelProgress(
        level: level,
        requirements: requirements,
        isAchieved: achieved,
        isCurrent: false,
        isLocked: false,
      );
    }).toList();

    int currentIndex = progress.indexWhere((p) => !p.isAchieved);
    if (currentIndex == -1) currentIndex = progress.length - 1;

    return List.generate(progress.length, (index) {
      final item = progress[index];

      return ChampionLevelProgress(
        level: item.level,
        requirements: item.requirements,
        isAchieved: item.isAchieved,
        isCurrent: index == currentIndex,
        isLocked: index > currentIndex,
      );
    });
  }

  static ChampionLevelProgress get championCurrentLevel {
    final levels = championLevelProgress;
    final current = levels.where((l) => l.isCurrent);

    if (current.isNotEmpty) {
      return current.first;
    }

    return levels.last;
  }

  /// Backward-compatible alias. Prefer championCurrentLevel.
  static ChampionLevelProgress get currentChampionLevel => championCurrentLevel;

  static TrainingPlan? get todayTrainingPlan {
    final today = DateTime.now();

    final plans = trainingPlanHistory
        .where((plan) => isSameDate(plan.trainingDateTime, today))
        .toList()
      ..sort((a, b) => b.trainingDateTime.compareTo(a.trainingDateTime));

    if (plans.isEmpty) return null;

    return plans.first;
  }

  /// Backward-compatible alias. Prefer todayTrainingPlan.
  static TrainingPlan? get todaysTrainingPlan => todayTrainingPlan;

  static List<TrainingPlan> get sortedTrainingPlans {
    final plans = [...trainingPlanHistory];

    plans.sort((a, b) {
      final today = DateTime.now();

      final aIsToday = isSameDate(a.trainingDateTime, today);
      final bIsToday = isSameDate(b.trainingDateTime, today);

      if (aIsToday && !bIsToday) return -1;
      if (!aIsToday && bIsToday) return 1;

      return a.trainingDateTime.compareTo(b.trainingDateTime);
    });

    return plans;
  }

  static void saveTrainingPlan(TrainingPlan plan) {
    final index = trainingPlanHistory.indexWhere(
      (existing) => isSameDate(
        existing.trainingDateTime,
        plan.trainingDateTime,
      ),
    );

    if (index >= 0) {
      trainingPlanHistory[index] = plan;
    } else {
      trainingPlanHistory.add(plan);
    }
  }

  static void saveTrainingGoal(TrainingGoal goal) {
    if (goal.period == GoalPeriod.weekly) {
      weeklyGoal = goal;
    } else {
      monthlyGoal = goal;
    }
  }

  static void saveMatchResult(MatchResult matchResult) {
    matchResults.add(matchResult);
  }

  static void saveSkillAssessment(SkillAssessment assessment) {
    skillAssessments.add(assessment);
  }

  static void saveOrReplaceTodayReflection(KidReflection reflection) {
    final index = reflectionHistory.indexWhere(
      (existing) => _isSameDay(existing.reflectionDate, reflection.reflectionDate),
    );

    if (index >= 0) {
      reflectionHistory[index] = reflection;
    } else {
      reflectionHistory.add(reflection);
    }
  }

  static void saveOrReplaceTodayFeedback(TrainingFeedback feedback) {
    final index = feedbackHistory.indexWhere(
      (existing) => _isSameDay(existing.feedbackDate, feedback.feedbackDate),
    );

    if (index >= 0) {
      feedbackHistory[index] = feedback;
    } else {
      feedbackHistory.add(feedback);
    }
  }

  static void saveOrReplaceTodayBadge(BadgeAward badge) {
    final index = badgeHistory.indexWhere(
      (existing) => _isSameDay(existing.awardedDate, badge.awardedDate),
    );

    if (index >= 0) {
      badgeHistory[index] = badge;
    } else {
      badgeHistory.add(badge);
    }
  }

  static List<JournalItem> get journalItems {
    final items = <JournalItem>[];

    for (final plan in trainingPlanHistory) {
      items.add(
        JournalItem(
          type: JournalItemType.trainingPlan,
          createdAt: plan.trainingDateTime,
          title: 'Training Plan',
          subtitle: plan.trainingTheme,
          emoji: '📅',
        ),
      );
    }

    for (final feedback in feedbackHistory) {
      items.add(
        JournalItem(
          type: JournalItemType.coachFeedback,
          createdAt: feedback.feedbackDate,
          title: 'Coach Feedback',
          subtitle: '+${feedback.rewardPoints} points • ${feedback.coachComments}',
          emoji: '⭐',
        ),
      );
    }

    for (final reflection in reflectionHistory) {
      items.add(
        JournalItem(
          type: JournalItemType.kidReflection,
          createdAt: reflection.reflectionDate,
          title: 'My Reflection',
          subtitle: reflection.feeling,
          emoji: '😊',
        ),
      );
    }

    for (final badge in badgeHistory) {
      items.add(
        JournalItem(
          type: JournalItemType.badgeAward,
          createdAt: badge.awardedDate,
          title: 'Badge Earned',
          subtitle: badge.badgeName,
          emoji: badge.emoji,
        ),
      );
    }

    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }
}
