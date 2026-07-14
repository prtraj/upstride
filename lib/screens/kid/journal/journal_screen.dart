import 'package:flutter/material.dart';

import 'package:squash_journey/models/badge_award.dart';
import 'package:squash_journey/models/kid_reflection.dart';
import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';
import 'package:squash_journey/models/match_result.dart';
import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/data/repositories/match_repository.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final MatchRepository _matchRepository = MatchRepository();

  List<MatchResult> _firestoreMatches = [];
  bool _isLoadingMatches = true;
  String? _matchLoadError;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    try {
      final matches = await _matchRepository.getMatches(
        childId: AppDataService.demoChildId,
      );

      if (!mounted) return;

      setState(() {
        _firestoreMatches = matches;
        _isLoadingMatches = false;
        _matchLoadError = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoadingMatches = false;
        _matchLoadError = 'Could not load match entries from Firestore.';
      });
    }
  }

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
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoadingMatches ? null : _loadMatches,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.filter_list_rounded),
          ),
        ],
      ),
      body: _isLoadingMatches
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadMatches,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  if (_matchLoadError != null) ...[
                    RoundedCard(
                      child: Text(
                        _matchLoadError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  ..._buildJournalGroups(
                    context,
                    feedbacks,
                    reflections,
                    badges,
                    _firestoreMatches,
                    trainingPlans,
                  ),
                ],
              ),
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
    final scoreText = match.games.isEmpty
        ? 'No score recorded'
        : match.games
            .map(
              (game) =>
                  '${game.playerScore}-${game.opponentScore}',
            )
            .join(', ');

    return _JournalRowShell(
      actor: 'Match',
      avatar: match.isMatchWon ? '🏆' : '🎾',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Match ${match.isMatchWon ? 'Won' : 'Lost'}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            match.opponentName.isEmpty
                ? 'Score: $scoreText'
                : 'vs ${match.opponentName} ($scoreText)',
          ),
          if (match.coachNotes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              match.coachNotes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}