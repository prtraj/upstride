import 'package:flutter/material.dart';

import '../models/training_plan.dart';
import '../services/app_data_service.dart';
import '../widgets/app_ui.dart';
import '../widgets/champion_progress_card.dart';
import '../widgets/coach_praise_card.dart';
import '../widgets/kid_bottom_nav.dart';
import '../widgets/kid_gradient_header.dart';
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
  Widget build(BuildContext context) {
    final latestFeedback = AppDataService.latestFeedback;
    final latestBadge = AppDataService.latestBadge;
    final latestReflection = AppDataService.latestReflection;
    final todayPlan = AppDataService.todayTrainingPlan;

    final championCurrentLevel = AppDataService.championCurrentLevel;

    final championProgress = ChampionProgress(
      currentLevel: championCurrentLevel.level.name,
      points: AppDataService.totalPoints,
      targetPoints: championCurrentLevel.level.requiredPoints,
      matchWins: AppDataService.matchWins,
      targetMatchWins: championCurrentLevel.level.requiredMatchWins,
      tournamentGoal: championCurrentLevel.level.requiredTournamentGoal ?? '',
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
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: const Text(
          'Praneetha',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: Column(
        children: [
          const KidGradientHeader(),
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
                              plan: todayPlan, canEdit: false,
                            ),
                          ),
                        );
                      },
                    )
                  else
                    RoundedCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const EmojiBadge(
                            emoji: '📅',
                            size: 52,
                            fontSize: 28,
                            backgroundColor: Color(0xFFF0E9FF),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                CapsLabel(text: 'Upcoming Training'),
                                SizedBox(height: 4),
                                Text(
                                  'No Training Plan Today',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text('Coach has not scheduled training yet.'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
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

                      if (mounted) {
                        setState(() {});
                      }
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
