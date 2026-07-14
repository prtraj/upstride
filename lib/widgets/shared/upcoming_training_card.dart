import 'package:flutter/material.dart';
import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class UpcomingTrainingCard extends StatelessWidget {
  const UpcomingTrainingCard({
    super.key,
    required this.plan,
  });

  final TrainingPlan plan;

  

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    final trainingDay = _formatDay(plan.trainingDateTime);
    final trainingDate = _formatDate(plan.trainingDateTime);
    final trainingTime = _formatTime(plan.trainingDateTime);
    final duration = '${plan.durationMinutes} min';
    
    return RoundedCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: CapsLabel(text: 'Upcoming Training', fontSize: 13)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TopInfoTile(
                  icon: Icons.calendar_month_rounded,
                  label: trainingDay,
                  value: trainingDate,
                ),
              ),
              const SizedBox(width: 1),
              Expanded(
                child: _TopInfoTile(
                  icon: Icons.access_time_rounded,
                  label: trainingTime,
                  value: duration,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            plan.trainingTheme.toUpperCase(),
            style: theme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${plan.coachName}\'s Plan',
            style: theme.bodyMedium?.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 12),
          _PlanRow(
            icon: Icons.directions_run,
            label: 'Warm-up',
            value: plan.warmups.join(' & '),
          ),
          _PlanRow(
            icon: Icons.sports_martial_arts,
            label: 'Drills',
            value: plan.drills.join('\n'),
          ),
          _PlanRow(
            icon: Icons.emoji_events_outlined,
            label: 'Match Play',
            value: plan.matchPlay.join('\n'),
          ),
          _PlanRow(
            icon: Icons.fitness_center,
            label: 'Fitness',
            value: plan.fitness.join(' & '),
          ),
          const Divider(height: 18),
          Row(
            children: [
              Text(
                "Today's Focus",
                style: theme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              const Text('⚡', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                plan.trainingFocus,
                style: theme.titleMedium?.copyWith(fontSize: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopInfoTile extends StatelessWidget {
  const _TopInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.tileBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CapsLabel(text: label, fontSize: 10),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppColors.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
String _formatDay(DateTime dateTime) {
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  return days[dateTime.weekday - 1];
}

String _formatDate(DateTime dateTime) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
}

String _formatTime(DateTime dateTime) {
  final hour = dateTime.hour;
  final minute = dateTime.minute.toString().padLeft(2, '0');
  final period = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;

  return '$displayHour:$minute $period';
}