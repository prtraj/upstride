import 'package:flutter/material.dart';

import '../services/app_data_service.dart';
import '../widgets/app_ui.dart';

class ChampionProgressDetailScreen extends StatelessWidget {
  const ChampionProgressDetailScreen({super.key});

  

  @override
  Widget build(BuildContext context) {
    
    final currentLevel = AppDataService.championCurrentLevel;
    final points = AppDataService.totalPoints;
    final matchWins = AppDataService.matchWins;

    final targetPoints = currentLevel.level.requiredPoints;
    final targetMatchWins = currentLevel.level.requiredMatchWins;
    final tournamentGoal =
        currentLevel.level.requiredTournamentGoal ?? 'Complete level goals';

    final pointsProgress = points / targetPoints;
    final winsProgress = targetMatchWins == 0 ? 0.0 : matchWins / targetMatchWins;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: Text('${currentLevel.level.name} Progress'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          children: [
            RoundedCard(
              child: Column(
                children: [
                  const Text('🏆', style: TextStyle(fontSize: 72)),
                  const SizedBox(height: 10),
                  Text(
                    currentLevel.level.name.toUpperCase(),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text('You’re doing great! Keep going!'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.cardGap),
            _ProgressRow(
              emoji: '⭐',
              title: 'Reward Points',
              valueText: '$points / $targetPoints',
              progress: pointsProgress,
            ),
            _ProgressRow(
              emoji: '🏃',
              title: 'Match Play Wins',
              valueText: '$matchWins / $targetMatchWins Wins',
              progress: winsProgress,
            ),
            RoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:  [
                  CapsLabel(text: 'SRFI Tournament Goal'),
                  SizedBox(height: 8),
                  Text(
                    tournamentGoal,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  SizedBox(height: 16),
                  _SrfiMilestoneRow(),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.cardGap),
            RoundedCard(
              child: Row(
                children: [
                  const Text('🎯', style: TextStyle(fontSize: 42)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CapsLabel(text: 'Next Milestone'),
                        SizedBox(height: 6),
                        Text(
                          tournamentGoal,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        SizedBox(height: 4),
                        Text('Keep pushing, champion!'),
                      ],
                    ),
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

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.emoji,
    required this.title,
    required this.valueText,
    required this.progress,
  });

  final String emoji;
  final String title;
  final String valueText;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: RoundedCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$emoji  $title',
                style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(valueText),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress.clamp(0, 1),
                minHeight: 8,
                backgroundColor: AppColors.tileBg,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SrfiMilestoneRow extends StatelessWidget {
  const _SrfiMilestoneRow();

  @override
  Widget build(BuildContext context) {
    const labels = ['R32', 'R16', 'QF', 'SF', 'F'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(labels.length, (index) {
        final active = index == 2;
        return Column(
          children: [
            Icon(
              active ? Icons.radio_button_checked : Icons.circle_outlined,
              color: active ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(labels[index]),
          ],
        );
      }),
    );
  }
}