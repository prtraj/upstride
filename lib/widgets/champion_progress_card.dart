import 'package:flutter/material.dart';
import '../models/training_plan.dart';
import 'app_ui.dart';

class ChampionProgressCard extends StatelessWidget {
  const ChampionProgressCard({
    super.key,
    required this.progress,
  });

  final ChampionProgress progress;

  @override
  Widget build(BuildContext context) {
    final pointProgress = progress.points / progress.targetPoints;

    return RoundedCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Text('🥈', style: TextStyle(fontSize: 56)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CapsLabel(text: 'My Journey', fontSize: 11),
                const SizedBox(height: 4),
                Text(
                  progress.currentLevel.toUpperCase(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 19,
                      ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: pointProgress.clamp(0.0, 1.0),
                    minHeight: 9,
                    backgroundColor: AppColors.tileBg,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${progress.points} / ${progress.targetPoints} Points',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 7),
                Text(
                  '⭐ ${progress.matchWins} / ${progress.targetMatchWins} Match Wins',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 5),
                Text(
                  '🎯 ${progress.tournamentGoal}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.primary,
            size: 28,
          ),
        ],
      ),
    );
  }
}