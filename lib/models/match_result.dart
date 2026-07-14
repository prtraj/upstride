enum MatchType {
  practice,
  school,
  local,
  srfi,
}

extension MatchTypeLabel on MatchType {
  String get label {
    switch (this) {
      case MatchType.practice:
        return 'Practice';
      case MatchType.school:
        return 'School';
      case MatchType.local:
        return 'Local';
      case MatchType.srfi:
        return 'SRFI';
    }
  }

  bool get isEventMatch => this != MatchType.practice;
}

class MatchGame {
  final int playerScore;
  final int opponentScore;

  const MatchGame({
    required this.playerScore,
    required this.opponentScore,
  });

  bool get isWin => playerScore > opponentScore;

  Map<String, dynamic> toMap() {
    return {
      'playerScore': playerScore,
      'opponentScore': opponentScore,
    };
  }

  factory MatchGame.fromMap(Map<String, dynamic> map) {
    return MatchGame(
      playerScore: (map['playerScore'] as num?)?.toInt() ?? 0,
      opponentScore: (map['opponentScore'] as num?)?.toInt() ?? 0,
    );
  }
}

class MatchResult {
  final String id;
  final DateTime matchDate;
  final String opponentId;
  final String opponentName;
  final MatchType matchType;
  final int bestOf;
  final List<MatchGame> games;
  final String coachNotes;
  final String? kidReflection;

  /// Used for School, Local and SRFI matches.
  final String? matchName;

  /// R32, R16, QF, SF or F.
  final String? matchStage;

  const MatchResult({
    required this.id,
    required this.matchDate,
    required this.opponentId,
    required this.opponentName,
    required this.matchType,
    required this.bestOf,
    required this.games,
    required this.coachNotes,
    this.kidReflection,
    this.matchName,
    this.matchStage,
  });

  int get gamesWon => games.where((game) => game.isWin).length;

  int get gamesLost => games.length - gamesWon;

  bool get isMatchWon => gamesWon > gamesLost;

  bool get isPracticeMatch => matchType == MatchType.practice;

  bool get isSchoolMatch => matchType == MatchType.school;

  bool get isLocalMatch => matchType == MatchType.local;

  bool get isSrfiMatch => matchType == MatchType.srfi;

  // Temporary compatibility getters used by older screens.
  String get result => isMatchWon ? 'Won' : 'Lost';

  String get score => games
      .map((game) => '${game.playerScore}-${game.opponentScore}')
      .join(', ');

  String get notes => coachNotes;

  Map<String, dynamic> toMap() {
    return {
      'matchDate': matchDate,
      'opponentId': opponentId,
      'opponentName': opponentName,
      'matchType': matchType.name,
      'bestOf': bestOf,
      'coachNotes': coachNotes,
      'kidReflection': kidReflection,
      'matchName': matchName,
      'matchStage': matchStage,
      'games': games.map((game) => game.toMap()).toList(),
    };
  }

  factory MatchResult.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
final rawMatchName =
    map['matchName'] as String?;

    return MatchResult(
      id: id,
      matchDate: _readDate(map['matchDate']),
      opponentId: map['opponentId'] as String? ?? '',
      opponentName: map['opponentName'] as String? ?? '',
        matchType: _readMatchType(
        map['matchType'] as String?,
        ),
      bestOf: (map['bestOf'] as num?)?.toInt() ?? 3,
      coachNotes: map['coachNotes'] as String? ?? '',
      kidReflection: map['kidReflection'] as String?,
        matchName: rawMatchName,
        matchStage:
    map['matchStage'] as String?,
      games: ((map['games'] as List<dynamic>?) ?? const [])
          .map(
            (game) => MatchGame.fromMap(
              Map<String, dynamic>.from(game as Map),
            ),
          )
          .toList(),
    );
  }

  static DateTime _readDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;

    try {
      return value.toDate() as DateTime;
    } catch (_) {
      return DateTime.now();
    }
  }

  static MatchType _readMatchType(String? rawType) {
  switch (rawType) {
    case 'practice':
      return MatchType.practice;
    case 'school':
      return MatchType.school;
    case 'local':
      return MatchType.local;
    case 'srfi':
      return MatchType.srfi;
    default:
      return MatchType.practice;
  }
}
}
