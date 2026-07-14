import 'package:flutter/material.dart';
import 'package:squash_journey/models/badge_award.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class BadgeDetailScreen extends StatelessWidget {
  const BadgeDetailScreen({
    super.key,
    required this.badge,
  });

  final BadgeAward badge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Badge Detail'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          children: [
            RoundedCard(
              child: Column(
                children: [
                  Text(badge.emoji, style: const TextStyle(fontSize: 88)),
                  const SizedBox(height: 12),
                  Text(
                    badge.badgeName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text('Awarded by ${badge.awardedBy}'),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  const CapsLabel(text: 'Why Earned'),
                  const SizedBox(height: 8),
                  Text(
                    badge.reason.isEmpty
                        ? 'Awarded for excellent training effort.'
                        : badge.reason,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}