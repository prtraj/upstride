import 'package:flutter/material.dart';
import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';
import 'package:squash_journey/widgets/coach/summary_stat.dart';



class StudentSummaryCard extends StatelessWidget {
  const StudentSummaryCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return RoundedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EmojiBadge(
                emoji: '🎾',
                size: 56,
                fontSize: 28,
                backgroundColor: Color(0xFFE8E0FF),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Praneetha', style: theme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Silver Champion · 900 pts',
                      style: theme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SummaryStat(
                  emoji: '🏅',
                  value: '6/8',
                  label: 'Match wins',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryStat(
                  emoji: '📅',
                  value: 'Tue 6 PM',
                  label: 'Next Training',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}