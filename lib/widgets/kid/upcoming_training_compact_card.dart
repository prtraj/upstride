import 'package:flutter/material.dart';
import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class UpcomingTrainingCompactCard extends StatelessWidget {
  const UpcomingTrainingCompactCard({
    super.key,
    required this.plan,
    required this.onTap,
  });

  final TrainingPlan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Row(
          children: [
            const EmojiBadge(
              emoji: '📅',
              size: 52,
              fontSize: 28,
              backgroundColor: Color(0xFFF0E9FF),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CapsLabel(text: 'Upcoming Training'),
                  const SizedBox(height: 4),
                  Text(
                    plan.trainingTheme,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tue, 18 June  •  6:00 PM',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onTap,
              child: const Text('VIEW PLAN'),
            ),
          ],
        ),
      ),
    );
  }
}