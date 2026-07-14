import 'package:flutter/material.dart';

import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';
import 'package:squash_journey/widgets/shared/training_date_badge.dart';
import 'package:squash_journey/screens/shared/training/training_plan_detail_screen.dart';

class TrainingPlanHistoryScreen extends StatefulWidget {
  const TrainingPlanHistoryScreen({super.key});

  @override
  State<TrainingPlanHistoryScreen> createState() =>
      _TrainingPlanHistoryScreenState();
}

class _TrainingPlanHistoryScreenState extends State<TrainingPlanHistoryScreen> {
  @override
  void initState() {
    super.initState();
    _loadTrainingPlans();
  }

  Future<void> _loadTrainingPlans() async {
    await AppDataService.loadTrainingPlansFromFirestore();
    if (mounted) {
      setState(() {});
    }
  }
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    final todayPlans = AppDataService.sortedTrainingPlans
        .where((plan) => AppDataService.isSameDate(
              plan.trainingDateTime,
              today,
            ))
        .toList();

    final upcomingPlans = AppDataService.sortedTrainingPlans
        .where((plan) =>
            plan.trainingDateTime.isAfter(today) &&
            !AppDataService.isSameDate(plan.trainingDateTime, today))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Training Plan History'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          _TodayHeader(today: today),
          const SizedBox(height: 12),

          if (todayPlans.isEmpty)
            const RoundedCard(
              child: Text(
                'No training plan added for today.',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          else
            ...todayPlans.map(
              (plan) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TrainingPlanHistoryCard(
                  plan: plan,
                  onTap: () => _openPlanDetail(plan),
                ),
              ),
            ),

          const SizedBox(height: 20),
          const Text(
            'Upcoming',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          if (upcomingPlans.isEmpty)
            const RoundedCard(
              child: Text(
                'No upcoming plans yet.',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          else
            ...upcomingPlans.map(
              (plan) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TrainingPlanHistoryCard(
                  plan: plan,
                  onTap: () => _openPlanDetail(plan),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openPlanDetail(TrainingPlan plan) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TrainingPlanDetailScreen(plan: plan, canEdit: true),
      ),
    );

    if (updated == true && mounted) {
      await _loadTrainingPlans();
    }
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.09),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(
            'Today • ${today.day} ${_month(today)} ${today.year}',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  static String _month(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[date.month - 1];
  }
}

class _TrainingPlanHistoryCard extends StatelessWidget {
  const _TrainingPlanHistoryCard({
    required this.plan,
    required this.onTap,
  });

  final TrainingPlan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.all(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Row(
          children: [
            TrainingDateBadge(date: plan.trainingDateTime),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.trainingTheme,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _timeRange(plan.trainingDateTime, plan.durationMinutes),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Focus: ${plan.trainingFocus}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${plan.warmups.length + plan.drills.length + plan.matchPlay.length + plan.fitness.length} activities planned',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primary,
            ),
          ],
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