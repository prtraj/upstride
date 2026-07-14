class ReflectionOption {
  final String label;
  final String emoji;

  const ReflectionOption({
    required this.label,
    required this.emoji,
  });
}

class ReflectionCatalog {
  static const wentWell = [
    ReflectionOption(label: 'Footwork', emoji: '👟'),
    ReflectionOption(label: 'Recovery to T', emoji: '⚡'),
    ReflectionOption(label: 'Backhand Drives', emoji: '🏸'),
    ReflectionOption(label: 'Forehand Drives', emoji: '🎾'),
    ReflectionOption(label: 'Match Focus', emoji: '🎯'),
  ];

  static const improve = [
    ReflectionOption(label: 'Speed', emoji: '🏃'),
    ReflectionOption(label: 'Confidence', emoji: '💪'),
    ReflectionOption(label: 'Shot Selection', emoji: '🧠'),
    ReflectionOption(label: 'Court Awareness', emoji: '👀'),
    ReflectionOption(label: 'Stamina', emoji: '🔥'),
    ReflectionOption(label: 'Fitness', emoji: '🏋️'),
  ];

  static String emojiFor(String label) {
    final all = [...wentWell, ...improve];

    return all
        .firstWhere(
          (item) => item.label == label,
          orElse: () => const ReflectionOption(label: '', emoji: '•'),
        )
        .emoji;
  }
}