import 'package:flutter/material.dart';

import 'package:squash_journey/models/champion_level.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/services/journey_stats_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  JourneyStats? _stats;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await JourneyStatsService().getJourneyStats(
        childId: AppDataService.demoChildId,
      );

      if (!mounted) return;

      setState(() {
        _stats = stats;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Could not load journey progress.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('My Journey'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadStats,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _loadStats,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    children: [
                      const CapsLabel(text: 'Champion Levels'),
                      const SizedBox(height: 12),
                      ..._stats!.levelProgress.map(
                        (level) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.cardGap,
                          ),
                          child: _JourneyLevelCard(progress: level),
                        ),
                      ),
                    ],
                  ),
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
                  (requirement) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        Icon(
                          requirement.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 17,
                          color: requirement.isCompleted
                              ? Colors.green
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            requirement.label,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: requirement.isCompleted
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
            const _StatusPill(
              label: 'ACHIEVED',
              color: Colors.green,
            )
          else if (progress.isCurrent)
            const _StatusPill(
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
