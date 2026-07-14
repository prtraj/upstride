import 'package:flutter/material.dart';

import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class TodaysRecognitionCard extends StatelessWidget {
  const TodaysRecognitionCard({
    super.key,
    required this.feedback,
    required this.onTap,
  });

  final TrainingFeedback? feedback;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeName = feedback?.badgeName?.trim();
    final hasRecognition = badgeName != null && badgeName.isNotEmpty;

    if (!hasRecognition) {
      return RoundedCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const EmojiBadge(
              emoji: '🌟',
              size: 54,
              fontSize: 28,
              backgroundColor: Color(0xFFFFF4D8),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CapsLabel(text: "Today's Recognition"),
                  SizedBox(height: 5),
                  Text(
                    'No recognition awarded yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Your latest badge recognition will appear here.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final currentFeedback = feedback!;
    final emoji = currentFeedback.badgeEmoji?.trim().isNotEmpty == true
        ? currentFeedback.badgeEmoji!
        : '🏅';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: RoundedCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF4C7),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 36),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CapsLabel(text: "Today's Recognition"),
                  const SizedBox(height: 5),
                  Text(
                    badgeName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '+${currentFeedback.rewardPoints} Reward Points',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${currentFeedback.coachName} recognised your effort.',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _relativeDate(currentFeedback.feedbackDate),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  static String _relativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final awardDay = DateTime(date.year, date.month, date.day);
    final difference = today.difference(awardDay).inDays;

    if (difference <= 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    return '$difference days ago';
  }
}
