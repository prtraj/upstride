import 'package:flutter/material.dart';

import '../services/app_data_service.dart';
import '../widgets/app_ui.dart';

class RewardsBadgesScreen extends StatelessWidget {
  const RewardsBadgesScreen({super.key});

  static const allBadges = [
    {'name': 'Consistency King', 'emoji': '🗓️'},
    {'name': 'Streak Star', 'emoji': '⭐'},
    {'name': 'Hard Worker', 'emoji': '🏋️'},
    {'name': 'First 100 Points', 'emoji': '💯'},
    {'name': 'Focus Master', 'emoji': '🎯'},
    {'name': 'Match Winner', 'emoji': '🏆'},
    {'name': 'Recovery Star', 'emoji': '⚡'},
    {'name': 'Champion Mindset', 'emoji': '🌟'},
  ];

  @override
  Widget build(BuildContext context) {
    final totalPoints = AppDataService.totalPoints;
    final earnedBadgeNames =
        AppDataService.badgeHistory.map((b) => b.badgeName).toSet();

    final currentLevel = AppDataService.championCurrentLevel;
    final pointsRemaining =
        (currentLevel.level.requiredPoints - totalPoints).clamp(0, 999999);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Rewards & Badges'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PointsHeroCard(points: totalPoints),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                CapsLabel(text: 'Badges'),
                Text(
                  'View All',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: allBadges.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.88,
              ),
              itemBuilder: (context, index) {
                final badge = allBadges[index];
                final earned = earnedBadgeNames.contains(badge['name']);

                return _BadgeTile(
                  emoji: badge['emoji']!,
                  name: badge['name']!,
                  earned: earned,
                );
              },
            ),

            const SizedBox(height: 24),

            _NextRewardCard(
              pointsRemaining: pointsRemaining,
              currentPoints: totalPoints,
              targetPoints: currentLevel.level.requiredPoints,
              nextLevelName: currentLevel.level.name,
            ),
          ],
        ),
      ),
    );
  }
}

class _PointsHeroCard extends StatelessWidget {
  const _PointsHeroCard({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.headerStart,
            AppColors.headerEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('⭐', style: TextStyle(fontSize: 70)),
          const SizedBox(width: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR POINTS',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                '$points',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const Text(
                'Keep going! You’re doing great!',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    required this.emoji,
    required this.name,
    required this.earned,
  });

  final String emoji;
  final String name;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: earned ? Colors.white : Colors.white.withOpacity(0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: earned
              ? AppColors.primary.withOpacity(0.15)
              : Colors.black.withOpacity(0.04),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Opacity(
              opacity: earned ? 1 : 0.35,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 36)),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (earned)
            const Positioned(
              right: 8,
              top: 8,
              child: Icon(
                Icons.check_circle_rounded,
                color: Colors.green,
                size: 18,
              ),
            )
          else
            const Positioned(
              right: 8,
              top: 8,
              child: Icon(
                Icons.lock_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ),
        ],
      ),
    );
  }
}

class _NextRewardCard extends StatelessWidget {
  const _NextRewardCard({
    required this.pointsRemaining,
    required this.currentPoints,
    required this.targetPoints,
    required this.nextLevelName,
  });

  final int pointsRemaining;
  final int currentPoints;
  final int targetPoints;
  final String nextLevelName;

  @override
  Widget build(BuildContext context) {
    final progress = targetPoints == 0 ? 0.0 : currentPoints / targetPoints;

    return RoundedCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          const Text('🎁', style: TextStyle(fontSize: 64)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CapsLabel(text: 'Next Reward'),
                const SizedBox(height: 8),
                Text(
                  pointsRemaining == 0
                      ? '$nextLevelName unlocked!'
                      : '$pointsRemaining more points to unlock',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  nextLevelName.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.tileBg,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text('$currentPoints / $targetPoints'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}