import 'package:flutter/material.dart';

import '../models/champion_level.dart';
import '../services/app_data_service.dart';
import '../widgets/app_ui.dart';

class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final levels = AppDataService.championLevelProgress;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('My Journey'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          const CapsLabel(text: 'Champion Levels'),
          const SizedBox(height: 12),
          ...levels.map(
            (level) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
              child: _JourneyLevelCard(progress: level),
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyLevelCard extends StatelessWidget {
  const _JourneyLevelCard({
    required this.progress,
  });

  final ChampionLevelProgress progress;

  @override
  Widget build(BuildContext context) {
    final borderColor = progress.isCurrent
        ? AppColors.primary
        : Colors.black.withOpacity(0.06);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: progress.isAchieved
            ? const Color(0xFFFFF8EA)
            : progress.isCurrent
                ? AppColors.primary.withOpacity(0.06)
                : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: borderColor,
          width: progress.isCurrent ? 1.6 : 1,
        ),
      ),
      child: Row(
        children: [
          Text(
            progress.level.emoji,
            style: TextStyle(
              fontSize: 58,
              color: progress.isLocked
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  progress.level.name.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: progress.isLocked
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ...progress.requirements.map(
                  (req) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        Icon(
                          req.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 17,
                          color: req.isCompleted
                              ? Colors.green
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            req.label,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: req.isCompleted
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (progress.isAchieved)
            _StatusPill(
              label: 'ACHIEVED',
              color: Colors.green,
            )
          else if (progress.isCurrent)
            _StatusPill(
              label: 'IN PROGRESS',
              color: AppColors.primary,
            )
          else
            const Icon(
              Icons.lock_rounded,
              color: AppColors.textSecondary,
            ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
