import 'package:flutter/material.dart';

import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/models/skill_assessment.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class TrainingFeedbackDetailScreen extends StatelessWidget {
  const TrainingFeedbackDetailScreen({
    super.key,
    required this.feedback,
  });

  final TrainingFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final assessment = feedback.skillAssessment;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Feedback Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            _coachSummaryCard(context),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _metricCard(
                    title: 'Reward Points',
                    value: '+${feedback.rewardPoints}',
                    icon: Icons.star_rounded,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _badgeCard(),
                ),
              ],
            ),

            const SizedBox(height: 14),

            _skillAssessmentCard(assessment),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _chipListCard(
                    title: 'What Improved Today?',
                    items: feedback.improvedAreas,
                    icon: Icons.trending_up_rounded,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _chipListCard(
                    title: 'Focus Next Training',
                    items: feedback.areasToImprove,
                    icon: Icons.track_changes_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            _commentsCard(),
          ],
        ),
      ),
    );
  }

  Widget _coachSummaryCard(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const _AvatarImage(
            assetPath: 'assets/images/coach_suraj_avatar.png',
            fallbackEmoji: '👨‍🏫',
            size: 62,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CapsLabel(text: 'Coach Suraj Says'),

                Text(
                  '+${feedback.rewardPoints} points earned',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),

                const SizedBox(height: 4),

                Text(
                  feedback.coachComments.isEmpty
                      ? 'Great effort today!'
                      : feedback.coachComments,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return RoundedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 8),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgeCard() {
    return RoundedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Badge Awarded',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            feedback.badgeEmoji ?? '🏅',
            style: const TextStyle(fontSize: 40),
          ),

          const SizedBox(height: 8),

          Text(
            feedback.badgeName ?? 'No Badge',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillAssessmentCard(
    SkillAssessment? assessment,
  ) {
    if (assessment == null) {
      return const SizedBox();
    }

    return RoundedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: CapsLabel(
              text: 'Session Skill Assessment',
            ),
          ),

          const SizedBox(height: 12),

          _skillRow(
              'Footwork / Movement',
              assessment.footworkMovement ~/ 20),

          _skillRow(
              'Recovery to T',
              assessment.recoveryToT ~/ 20),

          _skillRow(
              'Short Accuracy',
              assessment.shortAccuracy ~/ 20),

          _skillRow(
              'Backhand Consistency',
              assessment.backhandConsistency ~/ 20),

          _skillRow(
              'Forehand Consistency',
              assessment.forehandConsistency ~/ 20),

          _skillRow(
              'Match Awareness',
              assessment.matchAwareness ~/ 20),
        ],
      ),
    );
  }

  Widget _skillRow(String title, int rating) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < rating
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipListCard({
    required String title,
    required List<String> items,
    required IconData icon,
  }) {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 8),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 10),

          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _commentsCard() {
    return RoundedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CapsLabel(text: 'Coach Comments'),

          const SizedBox(height: 10),

          Text(
            feedback.coachComments.isEmpty
                ? 'Great effort today!'
                : feedback.coachComments,
          ),
        ],
      ),
    );
  }
}
class _AvatarImage extends StatelessWidget {
  const _AvatarImage({
    required this.assetPath,
    required this.fallbackEmoji,
    required this.size,
  });

  final String assetPath;
  final String fallbackEmoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Center(
              child: Text(
                fallbackEmoji,
                style: TextStyle(fontSize: size * 0.48),
              ),
            );
          },
        ),
      ),
    );
  }
}