import 'package:flutter/material.dart';
import '../models/training_plan.dart';
import 'app_ui.dart';

class CoachPraiseCard extends StatelessWidget {
  const CoachPraiseCard({
    super.key,
    required this.praise,
    required this.onTap,
  });

  final CoachPraise praise;
  final VoidCallback onTap;

 @override
Widget build(BuildContext context) {
  return InkWell(
    borderRadius: BorderRadius.circular(AppRadius.card),
    onTap: onTap,
    child: RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const EmojiBadge(
            emoji: '👨‍🏫',
            size: 52,
            fontSize: 28,
            backgroundColor: Color(0xFFE3F0FF),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CapsLabel(
                  text: '${praise.coachName} Says',
                  fontSize: 11,
                ),

                const SizedBox(height: 4),

                Text(
                  praise.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                ),

                const SizedBox(height: 2),

                Text(
                  praise.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                      ),
                ),
              ],
            ),
          ),

          if (onTap != null)
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primary,
              size: 24,
            ),
        ],
      ),
    ),
  );
}
}