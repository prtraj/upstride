import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:squash_journey/models/match_result.dart';

class MatchRepository {
  MatchRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _matchesRef(
    String childId,
  ) {
    return _firestore
        .collection('children')
        .doc(childId)
        .collection('matches');
  }

  Future<void> saveMatch({
    required String childId,
    required MatchResult match,
  }) async {
    await _matchesRef(childId).doc(match.id).set({
      'matchDate': Timestamp.fromDate(match.matchDate),
      'opponentId': match.opponentId,
      'opponentName': match.opponentName,
      'matchType': match.matchType.name,
      'bestOf': match.bestOf,
      'coachNotes': match.coachNotes,
      'kidReflection': match.kidReflection,
      'matchName': match.matchName,
      'matchStage': match.matchStage,
      'games': match.games
          .map(
            (game) => {
              'playerScore': game.playerScore,
              'opponentScore': game.opponentScore,
            },
          )
          .toList(),
      'gamesWon': match.gamesWon,
      'gamesLost': match.gamesLost,
      'result': match.isMatchWon ? 'win' : 'loss',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<MatchResult>> getMatches({
    required String childId,
  }) async {
    final snapshot = await _matchesRef(childId)
        .orderBy('matchDate', descending: true)
        .get();

    return snapshot.docs
        .map(
          (document) => MatchResult.fromMap(
            document.id,
            document.data(),
          ),
        )
        .toList();
  }

  Future<void> saveKidReflection({
    required String childId,
    required String matchId,
    required String reflection,
  }) async {
    await _matchesRef(childId).doc(matchId).update({
      'kidReflection': reflection.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
