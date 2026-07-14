import 'package:flutter/material.dart';

import 'package:squash_journey/data/champion_catalog.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/services/journey_stats_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class ChampionProgressDetailScreen extends StatefulWidget {
  const ChampionProgressDetailScreen({super.key});

  @override
  State<ChampionProgressDetailScreen> createState() =>
      _ChampionProgressDetailScreenState();
}

class _ChampionProgressDetailScreenState
    extends State<ChampionProgressDetailScreen> {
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
        _error = 'Could not load champion progress.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallback = AppDataService.championLevels.first;
    final stats = _stats;

    final level = stats?.currentLevel ?? fallback;
    final points = stats?.currentLevelPoints ?? 0;
    final wins = stats?.currentLevelMatchWins ?? 0;
    final targetPoints = stats?.targetPoints ?? level.requiredPoints;
    final targetWins = stats?.targetMatchWins ?? level.requiredMatchWins;
    final tournamentGoal = stats?.tournamentGoal ??
        level.requiredTournamentGoal ??
        'Complete level goals';

    final pointProgress =
        targetPoints == 0 ? 0.0 : points / targetPoints;
    final winProgress =
        targetWins == 0 ? 0.0 : wins / targetWins;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: Text('${level.name} Progress'),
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
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    child: Column(
                      children: [
                        RoundedCard(
                          child: Column(
                            children: [
                              Image.asset(
                                ChampionCatalog.medalAssetFor(level.name),
                                width: 86,
                                height: 86,
                                errorBuilder: (_, __, ___) => const Text(
                                  '🏅',
                                  style: TextStyle(fontSize: 72),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                level.name.toUpperCase(),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'You’re doing great! Keep going!',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.cardGap),
                        _ProgressRow(
                          emoji: '⭐',
                          title: 'Reward Points',
                          valueText: '$points / $targetPoints',
                          progress: pointProgress,
                        ),
                        if ((stats?.pendingCarryOverPoints ?? 0) > 0) ...[
                          RoundedCard(
                            child: Row(
                              children: [
                                const Text(
                                  '✨',
                                  style: TextStyle(fontSize: 30),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    '${stats!.pendingCarryOverPoints} bonus '
                                    'points are ready to carry forward once '
                                    'all ${level.name} goals are complete.',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.cardGap),
                        ],
                        _ProgressRow(
                          emoji: '🏃',
                          title: 'Match Play Wins',
                          valueText: '$wins / $targetWins Wins',
                          progress: winProgress,
                        ),
                        RoundedCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const CapsLabel(
                                text: 'SRFI Tournament Goal',
                              ),
                              const SizedBox(height: 8),
                              Text(
                                tournamentGoal,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const _SrfiMilestoneRow(),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.cardGap),
                        RoundedCard(
                          child: Row(
                            children: [
                              const Text(
                                '🎯',
                                style: TextStyle(fontSize: 42),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const CapsLabel(
                                      text: 'Next Milestone',
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      tournamentGoal,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Keep pushing, champion!',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
            Text(
              '$emoji  $title',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(valueText),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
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
        return Column(
          children: [
            Icon(
              Icons.circle_outlined,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(labels[index]),
          ],
        );
      }),
    );
  }
}
