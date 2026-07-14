import 'package:flutter/material.dart';

import 'package:squash_journey/data/badge_catalog.dart';
import 'package:squash_journey/models/badge_award.dart';
import 'package:squash_journey/models/skill_assessment.dart';
import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';
import 'package:squash_journey/data/repositories/training_feedback_repository.dart';

class TrainingFeedbackScreen extends StatefulWidget {
  const TrainingFeedbackScreen({super.key});

  @override
  State<TrainingFeedbackScreen> createState() => _TrainingFeedbackScreenState();
}

class _TrainingFeedbackScreenState extends State<TrainingFeedbackScreen> {
  int? selectedRewardPoints;
  String? selectedBadgeName;
  String? selectedBadgeEmoji;

  int footworkMovement = 0;
  int recoveryToT = 0;
  int shortAccuracy = 0;
  int backhandConsistency = 0;
  int forehandConsistency = 0;
  int matchAwareness = 0;

  final customPointsController = TextEditingController();
  final commentsController = TextEditingController();

  final selectedImproved = <String>{};
  final selectedNeedsImprovement = <String>{};

  final rewardOptions = [25, 50, 75, 100];

  final badgeOptions = BadgeCatalog.all;

  final improvedOptions = const [
    'Recovery to T',
    'Footwork',
    'Backhand Drives',
    'Forehand Drives',
    'Match Focus',
  ];

  final needsImprovementOptions = const [
    'Speed',
    'Court Awareness',
    'Shot Selection',
    'Confidence',
    'Recovery',
  ];

  int get effectiveRewardPoints {
    final custom = int.tryParse(customPointsController.text.trim());
    if (custom != null && custom > 0) return custom;
    return selectedRewardPoints ?? 0;
  }

  @override
  void dispose() {
    customPointsController.dispose();
    commentsController.dispose();
    super.dispose();
  }

  Future<void> _saveFeedback() async {
   final assessment = SkillAssessment(
    assessedAt: DateTime.now(),
    footworkMovement: footworkMovement * 20,
    recoveryToT: recoveryToT * 20,
    shortAccuracy: shortAccuracy * 20,
    backhandConsistency: backhandConsistency * 20,
    forehandConsistency: forehandConsistency * 20,
    matchAwareness: matchAwareness * 20,
  );
final feedback = TrainingFeedback(
    feedbackDate: DateTime.now(),
    coachName: 'Coach Suraj',
    rewardPoints: effectiveRewardPoints,
    improvedAreas: selectedImproved.toList(),
    areasToImprove: selectedNeedsImprovement.toList(),
    coachComments: commentsController.text.trim(),
    badgeName: selectedBadgeName,
    badgeEmoji: selectedBadgeEmoji,
    skillAssessment: assessment,
  );
     AppDataService.saveOrReplaceTodayFeedback(feedback);
  AppDataService.saveSkillAssessment(assessment);
  await TrainingFeedbackRepository().saveFeedback(
    childId: AppDataService.demoChildId,
    feedback: feedback,
  );

    if (selectedBadgeName != null && selectedBadgeEmoji != null) {
    AppDataService.saveOrReplaceTodayBadge(
      BadgeAward(
        badgeName: selectedBadgeName!,
        emoji: selectedBadgeEmoji!,
        awardedBy: 'Coach Suraj',
        awardedDate: DateTime.now(),
        reason: commentsController.text.trim().isEmpty
            ? 'Awarded for excellent training effort.'
            : commentsController.text.trim(),
      ),
    );
  }

    if (!mounted) return;
  Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  backgroundColor: AppColors.cream,
  resizeToAvoidBottomInset: true,
  appBar: AppBar(
    backgroundColor: AppColors.cream,
    title: const Text('Give Feedback'),
  ),
  body: SafeArea(
  child: ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 150),
    children: [
      _studentHeader(context),
      const SizedBox(height: 14),

      _rewardPointsSection(),
      const SizedBox(height: 14),

      _badgeAwardSection(),
      const SizedBox(height: 14),

      _skillAssessmentSection(),
      const SizedBox(height: 14),

      _chipsSection(
        title: 'What improved today?',
        options: improvedOptions,
        selected: selectedImproved,
      ),
      const SizedBox(height: 14),

      _chipsSection(
        title: 'Focus next training',
        options: needsImprovementOptions,
        selected: selectedNeedsImprovement,
      ),
      const SizedBox(height: 14),

      _commentsSection(),
      const SizedBox(height: 40),
    ],
  ),
),
  bottomNavigationBar: SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton.icon(
        onPressed: _saveFeedback,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Save Feedback'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    ),
  ),
);
  }

  Widget _studentHeader(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const _AvatarImage(
            assetPath: 'assets/images/praneetha_avatar.png',
            fallbackEmoji: '👧',
            size: 72,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Praneetha',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Training Feedback',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardPointsSection() {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CapsLabel(text: 'Reward Points optional'),
          const SizedBox(height: 12),
          Row(
            children: rewardOptions.map((points) {
              final selected = selectedRewardPoints == points &&
                  customPointsController.text.trim().isEmpty;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                    setState(() {
                        if (selectedRewardPoints == points) {
                        selectedRewardPoints = null;
                        } else {
                        selectedRewardPoints = points;
                        customPointsController.clear();
                        }
                    });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(0.18),
                        ),
                      ),
                      child: Text(
                        '+$points',
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: customPointsController,
            keyboardType: TextInputType.number,
            onChanged: (_) {
              setState(() {
                if (customPointsController.text.trim().isNotEmpty) {
                  selectedRewardPoints = null;
                }
              });
            },
            decoration: InputDecoration(
              labelText: 'Custom Points',
              hintText: 'Example: 150',
              suffixIcon: const Icon(Icons.edit_rounded),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgeAwardSection() {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CapsLabel(text: 'Badge Award Optional'),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: badgeOptions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              final badge = badgeOptions[index];
              final name = badge.name;
              final emoji = badge.emoji;
              final selected = selectedBadgeName == name;

              return GestureDetector(
                onTap: () {
                setState(() {
                    if (selectedBadgeName == name) {
                    selectedBadgeName = null;
                    selectedBadgeEmoji = null;
                    } else {
                    selectedBadgeName = name;
                    selectedBadgeEmoji = emoji;
                    }
                });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary.withOpacity(0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : Colors.black.withOpacity(0.06),
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                emoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (selected)
                        const Positioned(
                          right: 6,
                          top: 6,
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap a badge to select',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillAssessmentSection() {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CapsLabel(text: 'Session Skill Assessment'),
          const SizedBox(height: 14),
          _skillRatingRow(
            label: 'Footwork / Movement',
            value: footworkMovement,
            onChanged: (v) => setState(() => footworkMovement = v),
          ),
          _skillRatingRow(
            label: 'Recovery to T',
            value: recoveryToT,
            onChanged: (v) => setState(() => recoveryToT = v),
          ),
          _skillRatingRow(
            label: 'Short Accuracy',
            value: shortAccuracy,
            onChanged: (v) => setState(() => shortAccuracy = v),
          ),
          _skillRatingRow(
            label: 'Backhand Consistency',
            value: backhandConsistency,
            onChanged: (v) => setState(() => backhandConsistency = v),
          ),
          _skillRatingRow(
            label: 'Forehand Consistency',
            value: forehandConsistency,
            onChanged: (v) => setState(() => forehandConsistency = v),
          ),
          _skillRatingRow(
            label: 'Match Awareness',
            value: matchAwareness,
            onChanged: (v) => setState(() => matchAwareness = v),
          ),
        ],
      ),
    );
  }

  Widget _skillRatingRow({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Row(
            children: List.generate(5, (index) {
              final starValue = index + 1;
              return GestureDetector(
                onTap: () => onChanged(starValue),
                child: Icon(
                  starValue <= value
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: starValue <= value
                      ? AppColors.primary
                      : AppColors.textSecondary.withOpacity(0.45),
                  size: 25,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _chipsSection({
    required String title,
    required List<String> options,
    required Set<String> selected,
  }) {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CapsLabel(text: title),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: options.map((option) {
              final isSelected = selected.contains(option);

              return ChoiceChip(
                label: Text(option),
                selected: isSelected,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
                onSelected: (_) {
                  setState(() {
                    if (isSelected) {
                      selected.remove(option);
                    } else {
                      selected.add(option);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _commentsSection() {
    return RoundedCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CapsLabel(text: 'Coach Comments'),
          const SizedBox(height: 12),
          TextField(
            controller: commentsController,
            maxLines: 5,
            maxLength: 250,
            decoration: InputDecoration(
              hintText:
                  'Example: Excellent movement today. Recovery after front court retrievals needs improvement.',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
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