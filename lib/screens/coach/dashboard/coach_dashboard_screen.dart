import 'package:flutter/material.dart';

import 'package:squash_journey/data/repositories/auth_repository.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/services/journey_stats_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';
import 'package:squash_journey/widgets/shared/training_date_badge.dart';
import 'package:squash_journey/screens/kid/progress/champion_progress_detail_screen.dart';
import 'package:squash_journey/screens/coach/training/goal_setting_screen.dart';
import 'package:squash_journey/screens/kid/journal/journal_screen.dart';
import 'package:squash_journey/screens/coach/feedback/kid_reflection_detail_screen.dart';
import 'package:squash_journey/screens/coach/matches/match_result_screen.dart';
import 'package:squash_journey/screens/coach/progress/progress_screen.dart';
import 'package:squash_journey/screens/coach/feedback/training_feedback_screen.dart';
import 'package:squash_journey/screens/coach/training/training_plan_history_screen.dart';
import 'package:squash_journey/screens/coach/training/training_plan_screen.dart';

class CoachDashboardScreen extends StatefulWidget {
  const CoachDashboardScreen({super.key});

  @override
  State<CoachDashboardScreen> createState() => _CoachDashboardScreenState();
}

class _CoachDashboardScreenState extends State<CoachDashboardScreen> {
  JourneyStats? _journeyStats;

  @override
  void initState() {
    super.initState();
    _loadTrainingPlans();
    _loadJourneyStats();
  }

  Future<void> _loadTrainingPlans() async {
    await AppDataService.loadTrainingPlansFromFirestore();
    if (mounted) setState(() {});
  }


  Future<void> _loadJourneyStats() async {
    try {
      final stats = await JourneyStatsService().getJourneyStats(
        childId: AppDataService.demoChildId,
      );

      if (!mounted) return;

      setState(() {
        _journeyStats = stats;
      });
    } catch (error) {
      // Keep the dashboard usable if Firestore is temporarily unavailable.
      // ignore: avoid_print
      print('Failed to load journey stats: $error');
    }
  }

  Future<void> _logout() async {
    await AuthRepository().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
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

  @override
  Widget build(BuildContext context) {
    final latestReflection = AppDataService.latestReflection;
    final stats = _journeyStats;
    final fallbackLevel = AppDataService.championLevels.first;
    final todayPlan = AppDataService.todayTrainingPlan;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          _CoachDashboardHeader(onLogout: _logout),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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

                    _StudentJourneyCard(
                      levelName:
                          stats?.currentLevel.name ?? fallbackLevel.name,
                      points: stats?.currentLevelPoints ?? 0,
                      targetPoints:
                          stats?.targetPoints ?? fallbackLevel.requiredPoints,
                      matchWins: stats?.currentLevelMatchWins ?? 0,
                      targetMatchWins: stats?.targetMatchWins ??
                          fallbackLevel.requiredMatchWins,
                      tournamentGoal: stats?.tournamentGoal ??
                          fallbackLevel.requiredTournamentGoal ??
                          'Complete level goals',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const ChampionProgressDetailScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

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
                            await _loadTrainingPlans();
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
                            await _loadJourneyStats();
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
                            await _loadJourneyStats();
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
                          title: 'View\nJournal',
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
                    _UpcomingTrainingPlanCard(
                      todayPlan: todayPlan,
                      timeRange: todayPlan == null
                          ? null
                          : _timeRange(
                              todayPlan.trainingDateTime,
                              todayPlan.durationMinutes,
                            ),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TrainingPlanHistoryScreen(),
                          ),
                        );
                        await _loadTrainingPlans();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoachDashboardHeader extends StatelessWidget {
  const _CoachDashboardHeader({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18, topPadding + 14, 14, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF5E16D8),
            Color(0xFF7C4DFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          const _AvatarImage(
            assetPath: 'assets/images/coach_suraj_avatar.png',
            fallbackEmoji: '👨‍🏫',
            size: 62,
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Coach Suraj',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Let's build champions together!",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const _NotificationCircle(count: 1),
          const SizedBox(width: 8),
          _HeaderIconButton(
            icon: Icons.logout_rounded,
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}

class _UpcomingTrainingPlanCard extends StatelessWidget {
  const _UpcomingTrainingPlanCard({
    required this.todayPlan,
    required this.timeRange,
    required this.onTap,
  });

  final dynamic todayPlan;
  final String? timeRange;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: RoundedCard(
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
                        : '$timeRange  •  Focus: ${todayPlan.trainingFocus}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
            colors: [AppColors.headerStart, AppColors.headerEnd],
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
                const _AvatarImage(
            assetPath: 'assets/images/praneetha_avatar.png',
            fallbackEmoji: '👧',
            size: 72,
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

class _NotificationCircle extends StatelessWidget {
  const _NotificationCircle({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.65)),
            color: Colors.white.withOpacity(0.12),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
        if (count > 0)
          Positioned(
            right: -1,
            top: -4,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: Color(0xFFFF3B30),
                shape: BoxShape.circle,
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.65)),
          color: Colors.white.withOpacity(0.12),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _AvatarImage extends StatelessWidget {
  const _AvatarImage({
    required this.assetPath,
    required this.fallbackEmoji,
    required this.size,
  });

  final String assetPath;
  final String fallbackEmoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Center(
              child: Text(
                fallbackEmoji,
                style: TextStyle(fontSize: size * 0.46),
              ),
            );
          },
        ),
      ),
    );
  }
}
