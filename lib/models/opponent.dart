class Opponent {
  final String id;
  final String name;
  final String? academy;
  final String? ageGroup;

  const Opponent({
    required this.id,
    required this.name,
    this.academy,
    this.ageGroup,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'academy': academy,
        'ageGroup': ageGroup,
      };

  factory Opponent.fromMap(String id, Map<String, dynamic> map) {
    return Opponent(
      id: id,
      name: map['name'] as String? ?? '',
      academy: map['academy'] as String?,
      ageGroup: map['ageGroup'] as String?,
    );
  }
}
