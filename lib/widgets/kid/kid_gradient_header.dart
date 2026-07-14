import 'package:flutter/material.dart';
import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class KidGradientHeader extends StatelessWidget {
  const KidGradientHeader();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, top + 12, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.headerStart, AppColors.headerEnd],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              color: const Color(0xFFFFE0EC),
            ),
            alignment: Alignment.center,
            child: const Text('👧', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi Praneetha! 👋',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 22,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Let's make today amazing!",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.88),
                        fontSize: 14,
                      ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.6)),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              color: Colors.white.withOpacity(0.95),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}