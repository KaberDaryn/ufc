// Chapter 19 – New Firebase Feature: Fight Predictions
// Users can vote on who they think will win an upcoming bout.
// Votes are stored in Firestore under:
//   fight_predictions/{eventSlug}_{boutIndex}/votes/{uid}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/remote/firebase_bootstrap.dart';

class FightPrediction {
  const FightPrediction({
    required this.uid,
    required this.displayName,
    required this.pickedCorner, // 'red' | 'blue'
    required this.createdAt,
  });

  final String uid;
  final String displayName;
  final String pickedCorner;
  final DateTime createdAt;
}

class PredictionTally {
  const PredictionTally({
    required this.redVotes,
    required this.blueVotes,
    required this.myVote,
  });

  const PredictionTally.empty()
      : redVotes = 0,
        blueVotes = 0,
        myVote = null;

  final int redVotes;
  final int blueVotes;
  final String? myVote; // null = hasn't voted

  int get total => redVotes + blueVotes;

  double get redPercent =>
      total == 0 ? 0.5 : redVotes / total;

  double get bluePercent =>
      total == 0 ? 0.5 : blueVotes / total;
}

class FirestorePredictionsRepository {
  Future<bool> ensureConfigured() => FirebaseBootstrap.ensureConfigured();

  String _docId(String eventSlug, int boutIndex) =>
      '${eventSlug}_bout$boutIndex';

  CollectionReference<Map<String, dynamic>> _votesCollection(
    String eventSlug,
    int boutIndex,
  ) {
    return FirebaseFirestore.instance
        .collection('fight_predictions')
        .doc(_docId(eventSlug, boutIndex))
        .collection('votes');
  }

  // Stream of live tally for a specific bout
  Stream<PredictionTally> watchTally({
    required String eventSlug,
    required int boutIndex,
    required String? uid,
  }) async* {
    if (!await ensureConfigured()) {
      yield const PredictionTally.empty();
      return;
    }
    yield* _votesCollection(eventSlug, boutIndex).snapshots().map((snapshot) {
      int red = 0, blue = 0;
      String? myVote;
      for (final doc in snapshot.docs) {
        final corner = doc.data()['corner'] as String?;
        if (corner == 'red') red++;
        if (corner == 'blue') blue++;
        if (uid != null && doc.id == uid) myVote = corner;
      }
      return PredictionTally(
        redVotes: red,
        blueVotes: blue,
        myVote: myVote,
      );
    });
  }

  // Cast or update a vote
  Future<CloudActionResult> castVote({
    required CloudAuthUser user,
    required String eventSlug,
    required int boutIndex,
    required String corner, // 'red' | 'blue'
  }) async {
    if (!await ensureConfigured()) {
      return const CloudActionResult.failure(
        'Firebase is not configured.',
      );
    }
    try {
      await _votesCollection(eventSlug, boutIndex).doc(user.uid).set({
        'corner': corner,
        'displayName': user.displayName,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return const CloudActionResult.success();
    } on Object catch (e) {
      return CloudActionResult.failure('$e');
    }
  }

  // Remove vote
  Future<CloudActionResult> retractVote({
    required CloudAuthUser user,
    required String eventSlug,
    required int boutIndex,
  }) async {
    if (!await ensureConfigured()) {
      return const CloudActionResult.failure('Firebase not configured.');
    }
    try {
      await _votesCollection(eventSlug, boutIndex).doc(user.uid).delete();
      return const CloudActionResult.success();
    } on Object catch (e) {
      return CloudActionResult.failure('$e');
    }
  }
}
