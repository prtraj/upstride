import 'package:flutter/material.dart';

import '../models/match_result.dart';
import '../services/app_data_service.dart';
import '../widgets/app_ui.dart';

class MatchResultScreen extends StatefulWidget {
  const MatchResultScreen({super.key});

  @override
  State<MatchResultScreen> createState() => _MatchResultScreenState();
}

class _MatchResultScreenState extends State<MatchResultScreen> {
  final opponentController = TextEditingController();
  final scoreController = TextEditingController();
  final notesController = TextEditingController();

  String matchType = 'Practice Match';
  String result = 'Won';

  @override
  void dispose() {
    opponentController.dispose();
    scoreController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void _saveMatchResult() {
    AppDataService.saveMatchResult(
      MatchResult(
        matchDate: DateTime.now(),
        opponentName: opponentController.text.trim(),
        matchType: matchType,
        result: result,
        score: scoreController.text.trim(),
        notes: notesController.text.trim(),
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
        title: const Text('Add Match Result'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _saveMatchResult,
            child: const Text('Save Match Result'),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CapsLabel(text: 'Match Type'),
            const SizedBox(height: 8),
            _choiceRow(
              values: const ['Practice Match', 'SRFI Tournament'],
              selected: matchType,
              onSelected: (value) => setState(() => matchType = value),
            ),
            const SizedBox(height: 22),

            const CapsLabel(text: 'Result'),
            const SizedBox(height: 8),
            _choiceRow(
              values: const ['Won', 'Lost'],
              selected: result,
              onSelected: (value) => setState(() => result = value),
            ),
            const SizedBox(height: 22),

            _textField(
              controller: opponentController,
              label: 'Opponent Name',
            ),
            const SizedBox(height: 16),

            _textField(
              controller: scoreController,
              label: 'Score',
              hint: 'Example: 3-1',
            ),
            const SizedBox(height: 16),

            _textField(
              controller: notesController,
              label: 'Notes',
              hint: 'Example: Controlled rallies well.',
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _choiceRow({
    required List<String> values,
    required String selected,
    required ValueChanged<String> onSelected,
  }) {
    return Wrap(
      spacing: 10,
      children: values.map((value) {
        final isSelected = value == selected;

        return ChoiceChip(
          label: Text(value),
          selected: isSelected,
          selectedColor: AppColors.primary.withOpacity(0.18),
          onSelected: (_) => onSelected(value),
        );
      }).toList(),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}