import 'package:flutter/material.dart';

import '../services/app_data_service.dart';
import '../widgets/app_ui.dart';
import '../widgets/training_date_badge.dart';
import 'champion_progress_detail_screen.dart';
import 'goal_setting_screen.dart';
import 'journal_screen.dart';
import 'kid_reflection_detail_screen.dart';
import 'match_result_screen.dart';
import 'progress_screen.dart';
import 'training_feedback_screen.dart';
import 'training_plan_history_screen.dart';
import 'training_plan_screen.dart';

class CoachDashboardScreen extends StatefulWidget {
  const CoachDashboardScreen({super.key});

  @override
  State<CoachDashboardScreen> createState() => _CoachDashboardScreenState();
}

class _CoachDashboardScreenState extends State<CoachDashboardScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    Future.microtask(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final latestReflection = AppDataService.latestReflection;
    final todayPlan = AppDataService.todayTrainingPlan;
    final championCurrentLevel = AppDataService.championCurrentLevel;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        title: const Text(
          'Coach Dashboard',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StudentJourneyCard(
                levelName: championCurrentLevel.level.name,
                points: AppDataService.totalPoints,
                targetPoints: championCurrentLevel.level.requiredPoints,
                matchWins: AppDataService.matchWins,
                targetMatchWins: championCurrentLevel.level.requiredMatchWins,
                tournamentGoal: championCurrentLevel.level.requiredTournamentGoal ??
                    'Complete level goals',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChampionProgressDetailScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              if (latestReflection != null) ...[
                _KidReflectionAlertCard(
                  feeling: latestReflection.feeling,
                  wentWell: latestReflection.wentWell.join(', '),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KidReflectionDetailScreen(
                          reflection: latestReflection,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],

              const CapsLabel(text: 'Quick Actions'),
              const SizedBox(height: 10),

              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
                children: [
                  _QuickActionTile(
                    icon: Icons.add_rounded,
                    title: 'Training\nPlan',
                    color: AppColors.primary,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TrainingPlanScreen(),
                        ),
                      );

                      if (mounted) setState(() {});
                    },
                  ),
                  _QuickActionTile(
                    icon: Icons.flag_rounded,
                    title: 'Set\nGoals',
                    color: Colors.orange,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GoalSettingScreen(),
                        ),
                      );

                      if (mounted) setState(() {});
                    },
                  ),
                  _QuickActionTile(
                    icon: Icons.emoji_events_rounded,
                    title: 'Match\nResult',
                    color: Colors.blue,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MatchResultScreen(),
                        ),
                      );

                      if (mounted) setState(() {});
                    },
                  ),
                  _QuickActionTile(
                    icon: Icons.star_rounded,
                    title: 'Add\nFeedback',
                    color: Colors.green,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TrainingFeedbackScreen(),
                        ),
                      );

                      if (mounted) setState(() {});
                    },
                  ),
                  _QuickActionTile(
                    icon: Icons.bar_chart_rounded,
                    title: 'View\nProgress',
                    color: Colors.deepPurple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProgressScreen(),
                        ),
                      );
                    },
                  ),
                  _QuickActionTile(
                    icon: Icons.book_rounded,
                    title: 'Training\nJournal',
                    color: Colors.indigo,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const JournalScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _UpcomingPlanDashboardCard(
                todayPlan: todayPlan,
                onOpenHistory: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TrainingPlanHistoryScreen(),
                    ),
                  );

                  if (mounted) setState(() {});
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timeRange(DateTime start, int durationMinutes) {
    final end = start.add(Duration(minutes: durationMinutes));
    return '${_formatTime(start)} – ${_formatTime(end)}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : hour > 12 ? hour - 12 : hour;

    return '$displayHour:$minute $suffix';
  }
}

class _StudentJourneyCard extends StatelessWidget {
  const _StudentJourneyCard({
    required this.levelName,
    required this.points,
    required this.targetPoints,
    required this.matchWins,
    required this.targetMatchWins,
    required this.tournamentGoal,
    required this.onTap,
  });

  final String levelName;
  final int points;
  final int targetPoints;
  final int matchWins;
  final int targetMatchWins;
  final String tournamentGoal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final completedDots = targetMatchWins == 0
        ? 0
        : ((matchWins / targetMatchWins) * 5).floor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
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
              color: AppColors.primary.withOpacity(0.2),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                const EmojiBadge(
                  emoji: '👧',
                  size: 60,
                  fontSize: 34,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Praneetha',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        levelName,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$points / $targetPoints Points',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  '$matchWins / $targetMatchWins Match Wins',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: List.generate(5, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(
                          index < completedDots
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: index < completedDots
                              ? Colors.greenAccent
                              : Colors.white.withOpacity(0.45),
                          size: 22,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
            if (tournamentGoal.isNotEmpty) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  tournamentGoal,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KidReflectionAlertCard extends StatelessWidget {
  const _KidReflectionAlertCard({
    required this.feeling,
    required this.wentWell,
    required this.onTap,
  });

  final String feeling;
  final String wentWell;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Row(
          children: [
            const EmojiBadge(
              emoji: '🔔',
              size: 50,
              fontSize: 26,
              backgroundColor: Color(0xFFEAF8EE),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CapsLabel(
                    text: 'New Kid Reflection',
                    color: Colors.green,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Praneetha submitted her reflection',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text('Feeling: $feeling'),
                  if (wentWell.isNotEmpty) Text('Went well: $wentWell'),
                ],
              ),
            ),
            TextButton(
              onPressed: onTap,
              child: const Text('VIEW'),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingPlanDashboardCard extends StatelessWidget {
  const _UpcomingPlanDashboardCard({
    required this.todayPlan,
    required this.onOpenHistory,
  });

  final dynamic todayPlan;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          TrainingDateBadge(
            date: todayPlan?.trainingDateTime ?? DateTime.now(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CapsLabel(text: 'Upcoming Training Plan'),
                const SizedBox(height: 6),
                Text(
                  todayPlan?.trainingTheme ?? 'No plan for today',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  todayPlan == null
                      ? 'Create or view planned days'
                      : '${_timeRange(todayPlan.trainingDateTime, todayPlan.durationMinutes)}  •  Focus: ${todayPlan.trainingFocus}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onOpenHistory,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View all plans',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeRange(DateTime start, int durationMinutes) {
    final end = start.add(Duration(minutes: durationMinutes));
    return '${_formatTime(start)} – ${_formatTime(end)}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : hour > 12 ? hour - 12 : hour;

    return '$displayHour:$minute $suffix';
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.all(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
