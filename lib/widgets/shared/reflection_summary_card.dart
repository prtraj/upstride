import 'package:flutter/material.dart';
import 'package:squash_journey/models/kid_reflection.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class ReflectionSummaryCard extends StatelessWidget {
  const ReflectionSummaryCard({
    super.key,
    required this.reflection,
    required this.onTap,
  });

  final KidReflection? reflection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = reflection == null
        ? 'No reflection yet'
        : 'Last Reflection: ${reflection!.feeling}';

    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Row(
          children: [
            EmojiBadge(
              emoji: reflection == null ? '✍️' : '😊',
              size: 52,
              fontSize: 28,
              backgroundColor: const Color(0xFFFFF3D9),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CapsLabel(text: 'My Reflection'),
                  const SizedBox(height: 4),
                  Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onTap,
              child: const Text('ADD REFLECTION'),
            ),
          ],
        ),
      ),
    );
  }
}