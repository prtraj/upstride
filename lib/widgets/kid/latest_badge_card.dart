import 'package:flutter/material.dart';

import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class LatestBadgeCard extends StatelessWidget {
  const LatestBadgeCard({
    super.key,
    required this.feedback,
    required this.onTap,
  });

  final TrainingFeedback? feedback;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeName = feedback?.badgeName?.trim();
    final hasBadge = badgeName != null && badgeName.isNotEmpty;

    if (!hasBadge) {
      return RoundedCard(
        padding: const EdgeInsets.all(14),
        child: const Row(
          children: [
            EmojiBadge(
              emoji: '🌟',
              size: 56,
              fontSize: 30,
              backgroundColor: Color(0xFFFFF4D8),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CapsLabel(text: 'Latest Badge'),
                  SizedBox(height: 5),
                  Text(
                    'No badge awarded yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Your latest badge will appear here.',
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

    final latestFeedback = feedback!;
    final emoji = latestFeedback.badgeEmoji?.trim().isNotEmpty == true
        ? latestFeedback.badgeEmoji!
        : '🏅';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: RoundedCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: Center(
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 42),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CapsLabel(text: 'Latest Badge'),
                  const SizedBox(height: 4),
                  Text(
                    badgeName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Awarded by ${latestFeedback.coachName}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    _relativeDate(latestFeedback.feedbackDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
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
    final badgeDay = DateTime(date.year, date.month, date.day);
    final days = today.difference(badgeDay).inDays;

    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return '$days days ago';

    final weeks = days ~/ 7;
    if (weeks == 1) return '1 week ago';
    if (weeks < 5) return '$weeks weeks ago';

    final months = days ~/ 30;
    return months <= 1 ? '1 month ago' : '$months months ago';
  }
}
