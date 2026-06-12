import 'package:flutter/material.dart';
import '../models/badge_award.dart';
import 'app_ui.dart';

class LatestBadgeCard extends StatelessWidget {
  const LatestBadgeCard({
    super.key,
    required this.badge,
    required this.onTap,
  });

  final BadgeAward? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (badge == null) {
      return RoundedCard(
        padding: const EdgeInsets.all(14),
        child: const Text('No badges yet'),
      );
    }

    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Row(
          children: [
            Text(badge!.emoji, style: const TextStyle(fontSize: 42)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CapsLabel(text: 'Latest Badge'),
                  const SizedBox(height: 4),
                  Text(
                    badge!.badgeName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  Text(
                    'Awarded by ${badge!.awardedBy}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    '2 days ago',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}