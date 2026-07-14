import 'package:flutter/material.dart';

import 'package:squash_journey/models/training_goal.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class GoalSettingScreen extends StatefulWidget {
  const GoalSettingScreen({super.key});

  @override
  State<GoalSettingScreen> createState() => _GoalSettingScreenState();
}

class _GoalSettingScreenState extends State<GoalSettingScreen> {
  GoalPeriod selectedPeriod = GoalPeriod.weekly;

  String primarySkill = AppDataService.squashSkills[0];
  String secondarySkill = AppDataService.squashSkills[2];

  final primaryTargetController = TextEditingController(text: '70');
  final secondaryTargetController = TextEditingController(text: '65');
  final matchWinsController = TextEditingController(text: '2');
  final trainingSessionsController = TextEditingController(text: '3');
  final notesController = TextEditingController();

  @override
  void dispose() {
    primaryTargetController.dispose();
    secondaryTargetController.dispose();
    matchWinsController.dispose();
    trainingSessionsController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void _saveGoal() {
    AppDataService.saveTrainingGoal(
      TrainingGoal(
        period: selectedPeriod,
        createdAt: DateTime.now(),
        skillGoals: [
          SkillGoal(
            skillName: primarySkill,
            targetScore: int.tryParse(primaryTargetController.text.trim()) ?? 70,
          ),
          SkillGoal(
            skillName: secondarySkill,
            targetScore:
                int.tryParse(secondaryTargetController.text.trim()) ?? 65,
          ),
        ],
        targetMatchWins: int.tryParse(matchWinsController.text.trim()) ?? 0,
        targetTrainingSessions:
            int.tryParse(trainingSessionsController.text.trim()) ?? 0,
        coachNotes: notesController.text.trim(),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('Set Goals'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _saveGoal,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Save Goals'),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CapsLabel(text: 'Goal Period'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _periodChip('Weekly', GoalPeriod.weekly),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _periodChip('Monthly', GoalPeriod.monthly),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _skillTargetCard(
              title: 'Primary Skill',
              selectedSkill: primarySkill,
              targetController: primaryTargetController,
              onChanged: (value) => setState(() => primarySkill = value!),
            ),

            const SizedBox(height: 16),

            _skillTargetCard(
              title: 'Secondary Skill',
              selectedSkill: secondarySkill,
              targetController: secondaryTargetController,
              onChanged: (value) => setState(() => secondarySkill = value!),
            ),

            const SizedBox(height: 16),

            RoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CapsLabel(text: 'Result Targets'),
                  const SizedBox(height: 14),
                  _numberField(
                    controller: matchWinsController,
                    label: 'Match Wins Target',
                  ),
                  const SizedBox(height: 14),
                  _numberField(
                    controller: trainingSessionsController,
                    label: 'Training Sessions Target',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            RoundedCard(
              child: TextField(
                controller: notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Coach Notes',
                  hintText: 'Example: Focus on recovery speed and movement.',
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodChip(String label, GoalPeriod period) {
    final selected = selectedPeriod == period;

    return GestureDetector(
      onTap: () => setState(() => selectedPeriod = period),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _skillTargetCard({
    required String title,
    required String selectedSkill,
    required TextEditingController targetController,
    required ValueChanged<String?> onChanged,
  }) {
    return RoundedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CapsLabel(text: title),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: selectedSkill,
            items: AppDataService.squashSkills
                .map(
                  (skill) => DropdownMenuItem(
                    value: skill,
                    child: Text(skill),
                  ),
                )
                .toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.tileBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _numberField(
            controller: targetController,
            label: 'Target Score (%)',
          ),
        ],
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        suffixText: label.contains('Score') ? '%' : null,
        filled: true,
        fillColor: AppColors.tileBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}