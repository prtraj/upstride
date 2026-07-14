import 'package:flutter/material.dart';
import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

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
          const _AvatarImage(
            assetPath: 'assets/images/coach_suraj_avatar.png',
            fallbackEmoji: '👨‍🏫',
            size: 62,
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