import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:squash_journey/models/opponent.dart';

class OpponentRepository {
  OpponentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('opponents');

  Future<Opponent> saveOpponent({
    required String name,
    String? academy,
    String? ageGroup,
  }) async {
    final normalizedName = name.trim();
    final id = _slug(normalizedName);

    final opponent = Opponent(
      id: id,
      name: normalizedName,
      academy: academy?.trim().isEmpty == true ? null : academy?.trim(),
      ageGroup: ageGroup?.trim().isEmpty == true ? null : ageGroup?.trim(),
    );

    await _collection.doc(id).set(
      opponent.toMap(),
      SetOptions(merge: true),
    );

    return opponent;
  }

  Future<List<Opponent>> getOpponents() async {
    final snapshot = await _collection.orderBy('name').get();

    return snapshot.docs
        .map((doc) => Opponent.fromMap(doc.id, doc.data()))
        .where((opponent) => opponent.name.isNotEmpty)
        .toList();
  }

  String _slug(String value) {
    final lower = value.toLowerCase().trim();
    final sanitized = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    return sanitized.replaceAll(RegExp(r'^_+|_+$'), '');
  }
}
