import 'package:flutter/material.dart';
import '../models/training_plan.dart';
import '../widgets/app_ui.dart';
import 'training_plan_screen.dart';

class TrainingPlanDetailScreen extends StatelessWidget {
  const TrainingPlanDetailScreen({
    super.key,
    required this.plan,
    this.canEdit = false,
  });

  final TrainingPlan plan;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        bottomNavigationBar: canEdit ? SafeArea(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: ElevatedButton.icon(
      onPressed: () async {
        final updated = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TrainingPlanScreen(
              existingPlan: plan,
            ),
          ),
        );

     
    if (updated == true && context.mounted) {
    Navigator.pop(context, true);
  }
  
      },
      icon: const Icon(Icons.edit_rounded),
      label: const Text('Edit Plan'),
    ),
  ),
) : null,
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Training Plan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CapsLabel(text: 'Training Theme'),
                  const SizedBox(height: 6),
                  Text(
                    plan.trainingTheme,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 20),
                  _section('Warm-up', plan.warmups),
                  _section('Drills', plan.drills),
                  _section('Match Play', plan.matchPlay),
                  _section('Fitness', plan.fitness),
                  const SizedBox(height: 12),
                  const CapsLabel(text: "Today's Focus"),
                  const SizedBox(height: 6),
                  Text('⚡ ${plan.trainingFocus}'),
                  const SizedBox(height: 16),
                  const CapsLabel(text: 'Coach Notes'),
                  const SizedBox(height: 6),
                  Text(plan.coachNotes),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CapsLabel(text: title),
          const SizedBox(height: 6),
          ...items.map((e) => Text('• $e')),
        ],
      ),
    );
  }
}