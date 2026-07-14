import 'package:flutter/material.dart';

import 'package:squash_journey/models/kid_reflection.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';
import 'package:squash_journey/data/repositories/kid_reflection_repository.dart';

class KidReflectionScreen extends StatefulWidget {
  const KidReflectionScreen({super.key});

  @override
  State<KidReflectionScreen> createState() => _KidReflectionScreenState();
}

class _KidReflectionScreenState extends State<KidReflectionScreen> {
  String selectedFeeling = '😊 Good';

  final feelings = [
    {'label': 'Amazing', 'value': '😍 Amazing', 'emoji': '😍'},
    {'label': 'Good', 'value': '😊 Good', 'emoji': '😊'},
    {'label': 'Okay', 'value': '😐 Okay', 'emoji': '😐'},
    {'label': 'Difficult', 'value': '😔 Difficult', 'emoji': '😔'},
  ];

  final wentWellOptions = [
    {'label': 'Movement', 'emoji': '🏃'},
    {'label': 'Match Play', 'emoji': '🎯'},
    {'label': 'Fitness', 'emoji': '💪'},
    {'label': 'Effort', 'emoji': '🔥'},
    {'label': 'Confidence', 'emoji': '😊'},
    {'label': 'Drills', 'emoji': '🏸'},
  ];

  final improveOptions = [
    {'label': 'Recovery', 'emoji': '⚡'},
    {'label': 'Backhand', 'emoji': '🏸'},
    {'label': 'Speed', 'emoji': '🏃'},
    {'label': 'Confidence', 'emoji': '🧠'},
    {'label': 'Fitness', 'emoji': '🏋️'},
    {'label': 'Focus', 'emoji': '🎯'},
  ];

  final selectedWentWell = <String>{};
  String selectedImprove = 'Recovery';

  Future<void> _saveReflection() async {


    final reflection = KidReflection(
  reflectionDate: DateTime.now(),
  feeling: selectedFeeling,
  wentWell: selectedWentWell.toList(),
  wantsToImprove: [selectedImprove],
  note: '',
);

AppDataService.saveOrReplaceTodayReflection(
  reflection,
);

await KidReflectionRepository().saveReflection(
  childId: AppDataService.demoChildId,
  reflection: reflection,
);

if (!mounted) return;
Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "How was today's training?",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: ElevatedButton(
            onPressed: _saveReflection,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            child: const Text(
              'Save Reflection ✨',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _feelingGrid(),
            const SizedBox(height: 28),
            _sectionTitle('What went well?', '(Select up to 2)'),
            const SizedBox(height: 12),
            _optionGrid(
              options: wentWellOptions,
              isSelected: (label) => selectedWentWell.contains(label),
              onTap: (label) {
                setState(() {
                  if (selectedWentWell.contains(label)) {
                    selectedWentWell.remove(label);
                  } else if (selectedWentWell.length < 2) {
                    selectedWentWell.add(label);
                  }
                });
              },
            ),
            const SizedBox(height: 30),
            _sectionTitle('What do you want to improve?', '(Select one)'),
            const SizedBox(height: 12),
            _optionGrid(
              options: improveOptions,
              isSelected: (label) => selectedImprove == label,
              onTap: (label) {
                setState(() => selectedImprove = label);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _feelingGrid() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: feelings.map((feeling) {
        final selected = selectedFeeling == feeling['value'];

        return GestureDetector(
          onTap: () {
            setState(() => selectedFeeling = feeling['value']!);
          },
          child: Container(
            width: 78,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary.withOpacity(0.08) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : Colors.transparent,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  feeling['emoji']!,
                  style: const TextStyle(fontSize: 30),
                ),
                const SizedBox(height: 8),
                Text(
                  feeling['label']!,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _optionGrid({
    required List<Map<String, String>> options,
    required bool Function(String label) isSelected,
    required void Function(String label) onTap,
  }) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: options.map((option) {
        final label = option['label']!;
        final selected = isSelected(label);

        return GestureDetector(
          onTap: () => onTap(label),
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary.withOpacity(0.08) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : Colors.black.withOpacity(0.06),
                width: selected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(option['emoji']!, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const TextSpan(text: '  '),
          TextSpan(
            text: subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}