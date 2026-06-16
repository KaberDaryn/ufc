import 'package:flutter_test/flutter_test.dart';
import 'package:ufc_app/data/remote/firestore_predictions_repository.dart';

void main() {
  group('PredictionTally', () {
    test('empty tally has 0 votes', () {
      const tally = PredictionTally.empty();
      expect(tally.redVotes, 0);
      expect(tally.blueVotes, 0);
      expect(tally.total, 0);
      expect(tally.myVote, null);
    });

    test('redPercent is 0.5 when no votes', () {
      const tally = PredictionTally.empty();
      expect(tally.redPercent, 0.5);
      expect(tally.bluePercent, 0.5);
    });

    test('redPercent calculates correctly', () {
      const tally = PredictionTally(redVotes: 3, blueVotes: 1, myVote: null);
      expect(tally.total, 4);
      expect(tally.redPercent, 0.75);
      expect(tally.bluePercent, 0.25);
    });

    test('myVote reflects user corner', () {
      const tally = PredictionTally(redVotes: 2, blueVotes: 3, myVote: 'red');
      expect(tally.myVote, 'red');
    });

    test('100% red when blue has zero votes', () {
      const tally = PredictionTally(redVotes: 5, blueVotes: 0, myVote: null);
      expect(tally.redPercent, 1.0);
      expect(tally.bluePercent, 0.0);
    });
  });
}
