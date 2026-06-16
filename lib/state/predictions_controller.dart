// State controller for Fight Predictions (Chapter 19 Firebase feature)

import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/remote/firestore_predictions_repository.dart';

class PredictionsController extends ChangeNotifier {
  PredictionsController(this._repository);

  final FirestorePredictionsRepository _repository;

  bool _isCasting = false;
  String? _errorMessage;

  bool get isCasting => _isCasting;
  String? get errorMessage => _errorMessage;

  Stream<PredictionTally> watchTally({
    required String eventSlug,
    required int boutIndex,
    required String? uid,
  }) {
    return _repository.watchTally(
      eventSlug: eventSlug,
      boutIndex: boutIndex,
      uid: uid,
    );
  }

  Future<void> castVote({
    required CloudAuthUser user,
    required String eventSlug,
    required int boutIndex,
    required String corner,
  }) async {
    _isCasting = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.castVote(
      user: user,
      eventSlug: eventSlug,
      boutIndex: boutIndex,
      corner: corner,
    );

    _isCasting = false;
    _errorMessage = result.message;
    notifyListeners();
  }

  Future<void> retractVote({
    required CloudAuthUser user,
    required String eventSlug,
    required int boutIndex,
  }) async {
    _isCasting = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.retractVote(
      user: user,
      eventSlug: eventSlug,
      boutIndex: boutIndex,
    );

    _isCasting = false;
    _errorMessage = result.message;
    notifyListeners();
  }
}
