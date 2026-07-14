import 'package:flutter/material.dart';

import 'package:squash_journey/models/training_goal.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Training Goals & Progress'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tabBar(),
            const SizedBox(height: 16),
            if (selectedTab == 0) _overview(),
            if (selectedTab == 1) _goalView(AppDataService.weeklyGoal, 'Weekly Goals'),
            if (selectedTab == 2) _goalView(AppDataService.monthlyGoal, 'Monthly Targets'),
          ],
        ),
      ),
    );
  }

  Widget _tabBar() {
    final tabs = ['Overview', 'Weekly Goals', 'Monthly Targets'];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = selectedTab == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _overview() {
    final assessment = AppDataService.latestSkillAssessment;

    final skills = [
      _SkillMetric('Footwork / Movement', assessment?.footworkMovement ?? 0, '👣'),
      _SkillMetric('Recovery to T', assessment?.recoveryToT ?? 0, '⚡'),
      _SkillMetric('Short Accuracy', assessment?.shortAccuracy ?? 0, '🎯'),
      _SkillMetric('Backhand Consistency', assessment?.backhandConsistency ?? 0, '💪'),
      _SkillMetric('Forehand Consistency', assessment?.forehandConsistency ?? 0, '🏸'),
      _SkillMetric('Match Awareness', assessment?.matchAwareness ?? 0, '🧠'),
    ];

    final avgSkill = skills.isEmpty
        ? 0
        : (skills.map((s) => s.score).reduce((a, b) => a + b) / skills.length)
            .round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RoundedCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const EmojiBadge(emoji: '👧', size: 54, fontSize: 30),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Praneetha\nSkill Progress Overview',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                '$avgSkill%',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                  fontSize: 28,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const CapsLabel(text: 'Key Progress Summary'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                'Match Wins',
                '${AppDataService.matchWins}',
                'Total wins',
                AppDataService.matchWins / 8,
                '🎯',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                'Training Plans',
                '${AppDataService.trainingPlanHistory.length}',
                'Created',
                AppDataService.trainingPlanHistory.length / 15,
                '📋',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                'Skill Score',
                '$avgSkill%',
                'Latest avg',
                avgSkill / 100,
                '📊',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const CapsLabel(text: 'Skill Improvement Tracker'),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: skills.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
          ),
          itemBuilder: (context, index) {
            return _skillCard(skills[index]);
          },
        ),
      ],
    );
  }

  Widget _goalView(TrainingGoal? goal, String title) {
    if (goal == null) {
      return RoundedCard(
        child: Text(
          'No $title set yet.\nAsk coach to use Set Goals.',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RoundedCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const EmojiBadge(emoji: '🎯', size: 54, fontSize: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
              Text(
                goal.period == GoalPeriod.weekly ? 'This Week' : 'This Month',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const CapsLabel(text: 'Skill Goals'),
        const SizedBox(height: 10),
        ...goal.skillGoals.map(
          (skillGoal) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _goalProgressRow(
              title: skillGoal.skillName,
              current: _currentSkillScore(skillGoal.skillName),
              target: skillGoal.targetScore,
              subtitle: 'Target skill improvement',
            ),
          ),
        ),
        _goalProgressRow(
          title: 'Match Wins',
          current: AppDataService.matchWins,
          target: goal.targetMatchWins,
          subtitle: 'Result target',
        ),
        _goalProgressRow(
          title: 'Training Plans',
          current: AppDataService.trainingPlanHistory.length,
          target: goal.targetTrainingSessions,
          subtitle: 'Training consistency',
        ),
        if (goal.coachNotes.isNotEmpty) ...[
          const SizedBox(height: 12),
          RoundedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CapsLabel(text: 'Coach Notes'),
                const SizedBox(height: 8),
                Text(goal.coachNotes),
              ],
            ),
          ),
        ],
      ],
    );
  }

  int _currentSkillScore(String skillName) {
    final a = AppDataService.latestSkillAssessment;
    if (a == null) return 0;

    switch (skillName) {
      case 'Footwork / Movement':
        return a.footworkMovement;
      case 'Recovery to T':
        return a.recoveryToT;
      case 'Short Accuracy':
        return a.shortAccuracy;
      case 'Backhand Consistency':
        return a.backhandConsistency;
      case 'Forehand Consistency':
        return a.forehandConsistency;
      case 'Match Awareness':
        return a.matchAwareness;
      default:
        return 0;
    }
  }

  Widget _summaryCard(
    String title,
    String value,
    String subtitle,
    double progress,
    String emoji,
  ) {
    return RoundedCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress.clamp(0, 1),
            color: AppColors.primary,
            backgroundColor: AppColors.tileBg,
          ),
        ],
      ),
    );
  }

  Widget _skillCard(_SkillMetric skill) {
    return RoundedCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(skill.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 6),
          Text(
            skill.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
          ),
          const Spacer(),
          Text('${skill.score}%', style: const TextStyle(fontWeight: FontWeight.w900)),
          LinearProgressIndicator(
            value: skill.score / 100,
            color: AppColors.primary,
            backgroundColor: AppColors.tileBg,
          ),
        ],
      ),
    );
  }

  Widget _goalProgressRow({
    required String title,
    required int current,
    required int target,
    required String subtitle,
  }) {
    final progress = target == 0 ? 0.0 : current / target;

    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const EmojiBadge(emoji: '🎯', size: 44, fontSize: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress.clamp(0, 1),
                  color: AppColors.primary,
                  backgroundColor: AppColors.tileBg,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$current / $target',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillMetric {
  final String name;
  final int score;
  final String emoji;

  const _SkillMetric(this.name, this.score, this.emoji);
}