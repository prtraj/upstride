import 'package:flutter/material.dart';

import 'package:squash_journey/data/badge_catalog.dart';
import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';
import 'package:squash_journey/screens/kid/feedback/training_feedback_detail_screen.dart';

class BadgeHistoryDetailScreen extends StatelessWidget {
  const BadgeHistoryDetailScreen({
    super.key,
    required this.badge,
    required this.awards,
  });

  final BadgeDefinition badge;
  final List<TrainingFeedback> awards;

  @override
  Widget build(BuildContext context) {
    final sortedAwards = [...awards]
      ..sort((a, b) => b.feedbackDate.compareTo(a.feedbackDate));

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: Text(badge.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        child: Column(
          children: [
            RoundedCard(
              child: Column(
                children: [
                  Text(
                    badge.emoji,
                    style: const TextStyle(fontSize: 92),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    badge.name,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    sortedAwards.isEmpty
                        ? 'Not earned yet'
                        : sortedAwards.length == 1
                            ? 'Awarded 1 time'
                            : 'Awarded ${sortedAwards.length} times',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  const CapsLabel(text: 'How to Earn It'),
                  const SizedBox(height: 8),
                  Text(
                    badge.description,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (sortedAwards.isEmpty)
              RoundedCard(
                child: Column(
                  children: const [
                    Icon(
                      Icons.lock_rounded,
                      size: 46,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Keep working toward this badge!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              )
            else ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: CapsLabel(text: 'Awarded History'),
              ),
              const SizedBox(height: 12),
              _AwardTimeline(
                badge: badge,
                awards: sortedAwards,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AwardTimeline extends StatelessWidget {
  const _AwardTimeline({
    required this.badge,
    required this.awards,
  });

  final BadgeDefinition badge;
  final List<TrainingFeedback> awards;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(awards.length, (index) {
        final feedback = awards[index];
        final isLast = index == awards.length - 1;

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TrainingFeedbackDetailScreen(
                  feedback: feedback,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 28,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 116,
                        color: AppColors.primary.withOpacity(0.25),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RoundedCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              _formatDate(feedback.feedbackDate),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF2C8),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '+${feedback.rewardPoints} pts',
                                style: const TextStyle(
                                  color: Color(0xFFB06A00),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          feedback.coachName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          feedback.coachComments.isEmpty
                              ? 'Recognised for ${badge.name}.'
                              : feedback.coachComments,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    final hour = date.hour == 0 ? 12 : (date.hour > 12 ? date.hour - 12 : date.hour);
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day} ${months[date.month - 1]} ${date.year} • '
        '$hour:$minute $period';
  }
}
