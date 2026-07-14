import 'package:flutter/material.dart';

import 'package:squash_journey/data/champion_catalog.dart';
import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class ChampionProgressCard extends StatelessWidget {
  const ChampionProgressCard({
    super.key,
    required this.progress,
  });

  final ChampionProgress progress;

  @override
  Widget build(BuildContext context) {
    final pointProgress = progress.targetPoints == 0
        ? 0.0
        : (progress.points / progress.targetPoints).clamp(0.0, 1.0);

    return RoundedCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 58,
            child: Center(
              child: Image.asset(
                ChampionCatalog.medalAssetFor(progress.currentLevel),
                width: 56,
                height: 56,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Text(
                  '🏅',
                  style: TextStyle(fontSize: 36),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CapsLabel(
                  text: 'My Journey',
                  fontSize: 10,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        progress.currentLevel.toUpperCase(),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: pointProgress,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFEDE8FA),
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Expanded(
                      child: _ProgressStat(
                        icon: '⭐',
                        value:
                            '${progress.points} / ${progress.targetPoints}',
                        label: 'Points',
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 34,
                      color: Colors.black.withOpacity(0.08),
                    ),
                    Expanded(
                      child: _ProgressStat(
                        icon: '🏆',
                        value:
                            '${progress.matchWins} / ${progress.targetMatchWins}',
                        label: 'Practice Wins',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🎯',
                      style: TextStyle(fontSize: 15),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Next Target: ${progress.tournamentGoal}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 17)),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
