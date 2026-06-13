import 'package:flutter/material.dart';

import '../data/repositories/auth_repository.dart';
import '../models/training_plan.dart';
import '../services/app_data_service.dart';
import '../widgets/app_ui.dart';
import '../widgets/champion_progress_card.dart';
import '../widgets/coach_praise_card.dart';
import '../widgets/kid_bottom_nav.dart';
import '../widgets/latest_badge_card.dart';
import '../widgets/reflection_summary_card.dart';
import '../widgets/upcoming_training_compact_card.dart';
import 'badge_detail_screen.dart';
import 'champion_progress_detail_screen.dart';
import 'journey_screen.dart';
import 'kid_reflection_screen.dart';
import 'rewards_badges_screen.dart';
import 'training_feedback_detail_screen.dart';
import 'training_plan_detail_screen.dart';

class KidDashboardScreen extends StatefulWidget {
  const KidDashboardScreen({super.key});

  @override
  State<KidDashboardScreen> createState() => _KidDashboardScreenState();
}

class _KidDashboardScreenState extends State<KidDashboardScreen> {
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadTrainingPlans();
  }

  Future<void> _loadTrainingPlans() async {
    await AppDataService.loadTrainingPlansFromFirestore();
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    await AuthRepository().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final latestFeedback = AppDataService.latestFeedback;
    final latestBadge = AppDataService.latestBadge;
    final latestReflection = AppDataService.latestReflection;
    final TrainingPlan? todayPlan = AppDataService.todayTrainingPlan;
    final currentLevel = AppDataService.championCurrentLevel;

    final championProgress = ChampionProgress(
      currentLevel: currentLevel.level.name,
      points: AppDataService.totalPoints,
      targetPoints: currentLevel.level.requiredPoints,
      matchWins: AppDataService.matchWins,
      targetMatchWins: currentLevel.level.requiredMatchWins,
      tournamentGoal: currentLevel.level.requiredTournamentGoal ?? '',
    );

    final coachPraise = latestFeedback == null
        ? const CoachPraise(
            coachName: 'Coach Suraj',
            title: 'No feedback yet',
            message: 'Coach feedback will appear here after training.',
          )
        : CoachPraise(
            coachName: latestFeedback.coachName,
            title: '+${latestFeedback.rewardPoints} points earned',
            message: latestFeedback.coachComments.isEmpty
                ? 'Good effort today!'
                : latestFeedback.coachComments,
          );

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          _KidDashboardHeader(onLogout: _logout),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screen,
                16,
                AppSpacing.screen,
                120 + MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChampionProgressDetailScreen(),
                        ),
                      );
                    },
                    child: ChampionProgressCard(progress: championProgress),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

                  LatestBadgeCard(
                    badge: latestBadge,
                    onTap: () {
                      if (latestBadge == null) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BadgeDetailScreen(badge: latestBadge),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

                  CoachPraiseCard(
  praise: coachPraise,
  onTap: latestFeedback == null
      ? () {}
      : () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TrainingFeedbackDetailScreen(
                feedback: latestFeedback,
              ),
            ),
          );
        },
),
                  const SizedBox(height: AppSpacing.cardGap),

                  if (todayPlan != null)
                    UpcomingTrainingCompactCard(
                      plan: todayPlan,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TrainingPlanDetailScreen(
                              plan: todayPlan,
                            ),
                          ),
                        );
                      },
                    )
                  else
                    const _NoTrainingPlanCard(),
                  const SizedBox(height: AppSpacing.cardGap),

                  ReflectionSummaryCard(
                    reflection: latestReflection,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KidReflectionScreen(),
                        ),
                      );
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: KidBottomNav(
        currentIndex: _navIndex,
        onTap: (i) {
          if (i == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const JourneyScreen(),
              ),
            );
            return;
          }
          if (i == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RewardsBadgesScreen(),
              ),
            );
            return;
          }
          setState(() => _navIndex = i);
        },
      ),
    );
  }
}

class _KidDashboardHeader extends StatelessWidget {
  const _KidDashboardHeader({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18, topPadding + 14, 14, 22),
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
            assetPath: 'assets/images/praneetha_avatar.png',
            fallbackEmoji: '👧',
            size: 72,
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi Praneetha! 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Let's become a Champion! 🏆",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const _NotificationCircle(count: 2),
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

class _NoTrainingPlanCard extends StatelessWidget {
  const _NoTrainingPlanCard();

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: const [
          EmojiBadge(
            emoji: '📅',
            size: 52,
            fontSize: 28,
            backgroundColor: Color(0xFFF0E9FF),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CapsLabel(text: 'Upcoming Training'),
                SizedBox(height: 4),
                Text(
                  'No training plan for today',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 2),
                Text('Coach has not scheduled today’s plan yet.'),
              ],
            ),
          ),
        ],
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
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.65)),
            color: Colors.white.withOpacity(0.12),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.white,
            size: 27,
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
      borderRadius: BorderRadius.circular(23),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.65)),
          color: Colors.white.withOpacity(0.12),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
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
                style: TextStyle(fontSize: size * 0.48),
              ),
            );
          },
        ),
      ),
    );
  }
}
