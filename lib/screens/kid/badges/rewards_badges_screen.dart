import 'package:flutter/material.dart';

import 'package:squash_journey/data/badge_catalog.dart';
import 'package:squash_journey/data/repositories/training_feedback_repository.dart';
import 'package:squash_journey/models/training_feedback.dart';
import 'package:squash_journey/services/app_data_service.dart';
import 'package:squash_journey/widgets/shared/app_ui.dart';
import 'package:squash_journey/screens/kid/badges/badge_history_detail_screen.dart';

enum _BadgeView {
  earned,
  all,
  locked,
}

class RewardsBadgesScreen extends StatefulWidget {
  const RewardsBadgesScreen({super.key});

  @override
  State<RewardsBadgesScreen> createState() => _RewardsBadgesScreenState();
}

class _RewardsBadgesScreenState extends State<RewardsBadgesScreen> {
  final TrainingFeedbackRepository _feedbackRepository =
      TrainingFeedbackRepository();

  List<TrainingFeedback> _feedbacks = [];
  _BadgeView _selectedView = _BadgeView.earned;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFeedbacks();
  }

  Future<void> _loadFeedbacks() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final feedbacks = await _feedbackRepository.getFeedbacks(
        childId: AppDataService.demoChildId,
      );

      if (!mounted) return;

      setState(() {
        _feedbacks = feedbacks;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Could not load badges. Please try again.';
      });
    }
  }

  Map<String, List<TrainingFeedback>> get _awardsByBadge {
    final result = <String, List<TrainingFeedback>>{};

    for (final feedback in _feedbacks) {
      final badgeName = feedback.badgeName?.trim();

      if (badgeName == null || badgeName.isEmpty) continue;

      result.putIfAbsent(badgeName, () => []);
      result[badgeName]!.add(feedback);
    }

    for (final awards in result.values) {
      awards.sort(
        (a, b) => b.feedbackDate.compareTo(a.feedbackDate),
      );
    }

    return result;
  }

  Set<String> get _earnedNames => _awardsByBadge.keys.toSet();

  List<BadgeDefinition> get _earnedBadges {
    return BadgeCatalog.all
        .where((badge) => _earnedNames.contains(badge.name))
        .toList();
  }

  List<BadgeDefinition> get _lockedBadges {
    return BadgeCatalog.all
        .where((badge) => !_earnedNames.contains(badge.name))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final earnedCount = _earnedBadges.length;
    final totalCount = BadgeCatalog.all.length;
    final lockedCount = _lockedBadges.length;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text('My Badges'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadFeedbacks,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadFeedbacks,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                children: [
                  if (_error != null) ...[
                    RoundedCard(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  _BadgeSummary(
                    earnedCount: earnedCount,
                    totalCount: totalCount,
                    lockedCount: lockedCount,
                    selectedView: _selectedView,
                    onSelected: (view) {
                      setState(() => _selectedView = view);
                    },
                  ),
                  const SizedBox(height: 22),
                  if (_selectedView == _BadgeView.earned)
                    _buildEarnedSection()
                  else if (_selectedView == _BadgeView.all)
                    _buildAllSection()
                  else
                    _buildLockedSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildEarnedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CapsLabel(text: 'Badges Earned'),
        const SizedBox(height: 12),
        if (_earnedBadges.isEmpty)
          const _EmptyState(
            emoji: '🌟',
            message: 'No badges earned yet. Keep training!',
          )
        else
          ..._earnedBadges.map(
            (badge) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _EarnedBadgeCard(
                badge: badge,
                awards: _awardsByBadge[badge.name] ?? const [],
                onTap: () => _openBadgeHistory(badge),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAllSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CapsLabel(text: 'Total Badges'),
        const SizedBox(height: 12),
        _BadgeTileGrid(
          badges: BadgeCatalog.all,
          lockedNames: const {},
          onTap: _openBadgeHistory,
        ),
      ],
    );
  }

  Widget _buildLockedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CapsLabel(text: 'To Be Unlocked'),
        const SizedBox(height: 12),
        if (_lockedBadges.isEmpty)
          const _EmptyState(
            emoji: '🏆',
            message: 'Every badge has been unlocked. Amazing!',
          )
        else
          _BadgeTileGrid(
            badges: _lockedBadges,
            lockedNames: _lockedBadges.map((badge) => badge.name).toSet(),
            onTap: _openBadgeHistory,
          ),
      ],
    );
  }

  void _openBadgeHistory(BadgeDefinition badge) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BadgeHistoryDetailScreen(
          badge: badge,
          awards: _awardsByBadge[badge.name] ?? const [],
        ),
      ),
    );
  }
}

class _BadgeSummary extends StatelessWidget {
  const _BadgeSummary({
    required this.earnedCount,
    required this.totalCount,
    required this.lockedCount,
    required this.selectedView,
    required this.onSelected,
  });

  final int earnedCount;
  final int totalCount;
  final int lockedCount;
  final _BadgeView selectedView;
  final ValueChanged<_BadgeView> onSelected;

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      child: Column(
        children: [
          const CapsLabel(text: 'Badge Summary'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  emoji: '🏅',
                  count: earnedCount,
                  label: 'Badges Earned',
                  selected: selectedView == _BadgeView.earned,
                  onTap: () => onSelected(_BadgeView.earned),
                ),
              ),
              _divider(),
              Expanded(
                child: _SummaryItem(
                  emoji: '⭐',
                  count: totalCount,
                  label: 'Total Badges',
                  selected: selectedView == _BadgeView.all,
                  onTap: () => onSelected(_BadgeView.all),
                ),
              ),
              _divider(),
              Expanded(
                child: _SummaryItem(
                  emoji: '🔒',
                  count: lockedCount,
                  label: 'To Unlock',
                  selected: selectedView == _BadgeView.locked,
                  onTap: () => onSelected(_BadgeView.locked),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 62,
      color: Colors.black.withOpacity(0.08),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.emoji,
    required this.count,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final int count;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 25)),
            const SizedBox(height: 3),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: selected
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EarnedBadgeCard extends StatelessWidget {
  const _EarnedBadgeCard({
    required this.badge,
    required this.awards,
    required this.onTap,
  });

  final BadgeDefinition badge;
  final List<TrainingFeedback> awards;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final latestAward = awards.first;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: RoundedCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF4C7),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                badge.emoji,
                style: const TextStyle(fontSize: 38),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    badge.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    awards.length == 1
                        ? 'Awarded 1 time'
                        : 'Awarded ${awards.length} times',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    badge.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Last awarded: ${_formatDate(latestAward.feedbackDate)}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _BadgeTileGrid extends StatelessWidget {
  const _BadgeTileGrid({
    required this.badges,
    required this.lockedNames,
    required this.onTap,
  });

  final List<BadgeDefinition> badges;
  final Set<String> lockedNames;
  final ValueChanged<BadgeDefinition> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: badges.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.86,
      ),
      itemBuilder: (context, index) {
        final badge = badges[index];
        final locked = lockedNames.contains(badge.name);

        return InkWell(
          onTap: () => onTap(badge),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.black.withOpacity(0.05),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Opacity(
                      opacity: locked ? 0.42 : 1,
                      child: Text(
                        badge.emoji,
                        style: const TextStyle(fontSize: 48),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      badge.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: locked
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      badge.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
                if (locked)
                  const Positioned(
                    right: 0,
                    top: 0,
                    child: Icon(
                      Icons.lock_rounded,
                      color: AppColors.textSecondary,
                      size: 19,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.emoji,
    required this.message,
  });

  final String emoji;
  final String message;

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 54)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
