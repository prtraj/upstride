class BadgeAward {
  final String badgeName;
  final String emoji;
  final String awardedBy;
  final DateTime awardedDate;
  final String reason;

  const BadgeAward({
    required this.badgeName,
    required this.emoji,
    required this.awardedBy,
    required this.awardedDate,
    required this.reason,
  });
}