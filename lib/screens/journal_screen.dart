import 'package:flutter/material.dart';

import '../models/badge_award.dart';
import '../models/kid_reflection.dart';
import '../models/training_feedback.dart';
import '../services/app_data_service.dart';
import '../widgets/app_ui.dart';
import '../models/match_result.dart';
import '../models/training_plan.dart';


class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final feedbacks = AppDataService.feedbackHistory;
    final reflections = AppDataService.reflectionHistory;
    final badges = AppDataService.badgeHistory;
    final trainingPlans = AppDataService.trainingPlanHistory;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Training Journal'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.filter_list_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          ..._buildJournalGroups(
            context,
            feedbacks,
            reflections,
            badges,
            AppDataService.matchResults,
            trainingPlans,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildJournalGroups(
    BuildContext context,
    List<TrainingFeedback> feedbacks,
    List<KidReflection> reflections,
    List<BadgeAward> badges,
    List<MatchResult> matches,
     List<TrainingPlan> trainingPlans,
  ) {
    final allDates = <DateTime>[
      ...feedbacks.map((e) => _dateOnly(e.feedbackDate)),
      ...reflections.map((e) => _dateOnly(e.reflectionDate)),
      ...badges.map((e) => _dateOnly(e.awardedDate)),
      ...matches.map((e) => _dateOnly(e.matchDate)),
      ...trainingPlans.map((e) => _dateOnly(e.trainingDateTime)),
    ].toSet().toList();

    allDates.sort((a, b) => b.compareTo(a));

    if (allDates.isEmpty) {
      return [
        const RoundedCard(
          child: Text('No journal entries yet.'),
        ),
      ];
    }

    final widgets = <Widget>[];

    for (final date in allDates) {
      final dayFeedbacks = feedbacks
          .where((e) => _dateOnly(e.feedbackDate) == date)
          .toList();

      final dayReflections = reflections
          .where((e) => _dateOnly(e.reflectionDate) == date)
          .toList();

      final dayBadges =
          badges.where((e) => _dateOnly(e.awardedDate) == date).toList();
    
      final dayMatches =
          matches.where((e) => _dateOnly(e.matchDate) == date).toList();
        
      final dayTrainingPlans = trainingPlans
        .where((e) => _dateOnly(e.trainingDateTime) == date)
        .toList();

      widgets.add(_DatePill(label: _formatDateLabel(date)));
      widgets.add(const SizedBox(height: 8));

      final maxCount = [
        dayFeedbacks.length,
        dayReflections.length,
        dayBadges.length,
        dayMatches.length,
        dayTrainingPlans.length,
      ].reduce((a, b) => a > b ? a : b);

      for (int i = 0; i < maxCount; i++) {
        widgets.add(
          RoundedCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (i < dayFeedbacks.length)
                  _CoachFeedbackJournalRow(
                    feedback: dayFeedbacks[i],
                  ),
                if (i < dayBadges.length)
                  _BadgeJournalRow(
                    badge: dayBadges[i],
                  ),
                if (i < dayReflections.length)
                  _KidReflectionJournalRow(
                    reflection: dayReflections[i],
                  ),
                if (i < dayMatches.length)
                 _MatchResultJournalRow(
                    match: dayMatches[i],
                  ),
                if (i < dayTrainingPlans.length)
                    _TrainingPlanJournalRow(
                        plan: dayTrainingPlans[i],
                  ),
              ],
            ),
          ),
        );
        widgets.add(const SizedBox(height: 16));
      }
    }

    return widgets;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (date == today) return 'Today';

    final yesterday = today.subtract(const Duration(days: 1));
    if (date == yesterday) return 'Yesterday';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _CoachFeedbackJournalRow extends StatelessWidget {
  const _CoachFeedbackJournalRow({required this.feedback});

  final TrainingFeedback feedback;

  @override
  Widget build(BuildContext context) {
    return _JournalRowShell(
      actor: 'Coach',
      avatar: '👨‍🏫', 
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '⭐ +${feedback.rewardPoints} Points',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            feedback.coachComments.isEmpty
                ? 'Good training effort.'
                : feedback.coachComments,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (feedback.badgeName != null) ...[
            const SizedBox(height: 6),
            Text(
              '${feedback.badgeEmoji ?? '🎖'} ${feedback.badgeName}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrainingPlanJournalRow extends StatelessWidget {
  const _TrainingPlanJournalRow({required this.plan});

  final TrainingPlan plan;

  @override
  Widget build(BuildContext context) {
    return _JournalRowShell(
      actor: 'Coach',
      avatar: '📅',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Training Plan Added',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            plan.trainingTheme,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Focus: ${plan.trainingFocus}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _BadgeJournalRow extends StatelessWidget {
  const _BadgeJournalRow({required this.badge});

  final BadgeAward badge;

  @override
  Widget build(BuildContext context) {
    return _JournalRowShell(
      actor: 'Badge',
      avatar: badge.emoji,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Badge Earned',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            badge.badgeName,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            badge.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _KidReflectionJournalRow extends StatelessWidget {
  const _KidReflectionJournalRow({required this.reflection});

  final KidReflection reflection;

  @override
  Widget build(BuildContext context) {
    return _JournalRowShell(
      actor: 'Praneetha',
      avatar: '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reflection.feeling,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          if (reflection.wentWell.isNotEmpty)
            Text('Best Part: ${reflection.wentWell.join(', ')}'),
          if (reflection.wantsToImprove.isNotEmpty)
            Text(
              'Want to Improve: ${reflection.wantsToImprove.join(', ')}',
            ),
          if (reflection.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              reflection.note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  String _emojiFromFeeling(String feeling) {
    if (feeling.contains('Loved')) return '😍';
    if (feeling.contains('Good')) return '😊';
    if (feeling.contains('Okay')) return '😐';
    if (feeling.contains('Difficult')) return '😔';
    return '😊';
  }
}

class _JournalRowShell extends StatelessWidget {
  const _JournalRowShell({
    required this.actor,
    required this.avatar,
    required this.child,
  });

  final String actor;
  final String avatar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 64,
              child: Column(
                children: [
                  Text(
                    actor,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    avatar,
                    style: const TextStyle(fontSize: 34),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 92,
              color: Colors.grey.withOpacity(0.18),
            ),
            const SizedBox(width: 14),
            Expanded(child: child),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchResultJournalRow extends StatelessWidget {
  const _MatchResultJournalRow({required this.match});

  final MatchResult match;

  @override
  Widget build(BuildContext context) {
    return _JournalRowShell(
      actor: 'Match',
      avatar: match.result == 'Won' ? '🏆' : '🎾',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Match ${match.result}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            match.opponentName.isEmpty
                ? 'Score: ${match.score}'
                : 'vs ${match.opponentName} (${match.score})',
          ),
          if (match.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              match.notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}