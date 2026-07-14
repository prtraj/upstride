import 'package:flutter/material.dart';
import 'package:squash_journey/models/kid_reflection.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class KidReflectionDetailScreen extends StatelessWidget {
  const KidReflectionDetailScreen({
    super.key,
    required this.reflection,
  });

  final KidReflection reflection;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Kid Reflection'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: RoundedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CapsLabel(text: 'How did training feel?'),
              const SizedBox(height: 8),
              Text(reflection.feeling),
              const SizedBox(height: 20),
              const CapsLabel(text: 'What went well?'),
              const SizedBox(height: 8),
              ...reflection.wentWell.map((e) => Text('✅ $e')),
              const SizedBox(height: 20),
              const CapsLabel(text: 'Wants to improve'),
              const SizedBox(height: 8),
              ...reflection.wantsToImprove.map((e) => Text('🎯 $e')),
              const SizedBox(height: 20),
              const CapsLabel(text: 'My Note'),
              const SizedBox(height: 8),
              Text(
                reflection.note.isEmpty
                    ? 'No note added.'
                    : reflection.note,
              ),
            ],
          ),
        ),
      ),
    );
  }
}