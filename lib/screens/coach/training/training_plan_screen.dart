import 'package:flutter/material.dart';

import 'package:squash_journey/models/training_plan.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';

class TrainingPlanScreen extends StatefulWidget {
  const TrainingPlanScreen({
    super.key,
    this.existingPlan,
  });

  final TrainingPlan? existingPlan;

  @override
  State<TrainingPlanScreen> createState() => _TrainingPlanScreenState();
}

class _TrainingPlanScreenState extends State<TrainingPlanScreen> {
  late TextEditingController themeController;
  late TextEditingController focusController;
  late TextEditingController notesController;
   TimeOfDay selectedTime =
    const TimeOfDay(hour: 18, minute: 0);

   DateTime selectedTrainingDate = DateTime.now();
    Future<void> _pickTrainingDate() async {
    final picked = await showDatePicker(
        context: context,
        initialDate: selectedTrainingDate,
        firstDate: DateTime.now().subtract(const Duration(days: 30)),
        lastDate: DateTime.now().add(const Duration(days: 180)),
    );

    if (picked != null) {
        setState(() => selectedTrainingDate = picked);
    }
    }
    Future<void> _pickTrainingTime() async {
    final picked = await showTimePicker(
        context: context,
        initialTime: selectedTime,
    );

    if (picked != null) {
        setState(() {
        selectedTime = picked;
        });
    }
    }

  final warmupOptions = [
    'Dynamic Stretch',
    'Ghosting',
    'Mobility',
  ];

  final drillOptions = [
    'Recovery to T',
    'Backhand Drives',
    'Forehand Drives',
    'Cross Court',
    'Volley Control',
    'Drop Shots',
  ];

  final matchPlayOptions = [
    'Conditioned Game',
    'Scoring Game',
    'Match Play',
  ];

  final fitnessOptions = [
    'Agility',
    'Endurance',
    'Strength',
    'Speed',
  ];

  final selectedWarmups = <String>{};
  final selectedDrills = <String>{};
  final selectedMatchPlay = <String>{};
  final selectedFitness = <String>{};

  @override
  void initState() {
    super.initState();

    final plan = widget.existingPlan ??
        AppDataService.todayTrainingPlan ??
        AppDataService.defaultTrainingPlan;
    selectedTrainingDate = plan.trainingDateTime;
    selectedTime = TimeOfDay(
      hour: plan.trainingDateTime.hour,
      minute: plan.trainingDateTime.minute,
    );

    themeController =
        TextEditingController(text: plan.trainingTheme);

    focusController =
        TextEditingController(text: plan.trainingFocus);

    notesController =
        TextEditingController(text: plan.coachNotes);

    selectedWarmups.addAll(plan.warmups);
    selectedDrills.addAll(plan.drills);
    selectedMatchPlay.addAll(plan.matchPlay);
    selectedFitness.addAll(plan.fitness);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: Text(widget.existingPlan == null
        ? 'Set Training Plan'
        : 'Edit Training Plan'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _savePlan,
            child: const Text('Save Training Plan'),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _textField(
              controller: themeController,
              label: 'Training Theme',
            ),

GestureDetector(
  onTap: _pickTrainingDate,
  child: RoundedCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '${selectedTrainingDate.day}/${selectedTrainingDate.month}/${selectedTrainingDate.year}',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        const Icon(Icons.edit_calendar_rounded, color: AppColors.primary),
      ],
    ),
  ),
),
const SizedBox(height: 16),

GestureDetector(
  onTap: _pickTrainingTime,
  child: RoundedCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        const Icon(
          Icons.access_time_rounded,
          color: AppColors.primary,
        ),
        const SizedBox(width: 12),

        Expanded(
          child: Text(
            selectedTime.format(context),
            style: const TextStyle(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),

        const Icon(
          Icons.edit,
          color: AppColors.primary,
        ),
      ],
    ),
  ),
),

            const SizedBox(height: 20),

            _buildSection(
              'Warm-up',
              warmupOptions,
              selectedWarmups,
            ),

            _buildSection(
              'Drills',
              drillOptions,
              selectedDrills,
            ),

            _buildSection(
              'Match Play',
              matchPlayOptions,
              selectedMatchPlay,
            ),

            _buildSection(
              'Fitness',
              fitnessOptions,
              selectedFitness,
            ),

            const SizedBox(height: 20),

            _textField(
              controller: focusController,
              label: 'Training Focus',
            ),

            const SizedBox(height: 20),

            _textField(
              controller: notesController,
              label: 'Coach Notes',
              maxLines: 4,
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _savePlan,
              child: const Text('Save Training Plan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    String title,
    List<String> options,
    Set<String> selected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.start,
          spacing: 8,
          runSpacing: 8,
          children: options.map((item) {
            return FilterChip(
              label: Text(item),
              selected: selected.contains(item),
              onSelected: (_) {
                setState(() {
                  if (selected.contains(item)) {
                    selected.remove(item);
                  } else {
                    selected.add(item);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Future<void> _savePlan() async {
    final plan = TrainingPlan(
      coachName: 'Coach Suraj',  
      trainingDateTime: DateTime(
  selectedTrainingDate.year,
  selectedTrainingDate.month,
  selectedTrainingDate.day,
  selectedTime.hour,
  selectedTime.minute,
),
      durationMinutes: 60,
      trainingTheme: themeController.text,
      warmups: selectedWarmups.toList(),
      drills: selectedDrills.toList(),
      matchPlay: selectedMatchPlay.toList(),
      fitness: selectedFitness.toList(),
      trainingFocus: focusController.text,
      coachNotes: notesController.text,
    );

    await AppDataService.saveTrainingPlan(plan);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }
}