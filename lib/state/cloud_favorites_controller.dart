import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';
import 'package:ufc_app/data/remote/firestore_favorites_repository.dart';

class CloudFavoritesController extends ChangeNotifier {
  CloudFavoritesController(this._repository);

  final FirestoreFavoritesRepository _repository;
  bool _isSyncing = false;
  String? _errorMessage;

  bool get isSyncing => _isSyncing;
  String? get errorMessage => _errorMessage;

  Stream<List<SavedItem>> watchFavorites(CloudAuthUser user) {
    return _repository.watchFavorites(user);
  }

  Future<void> saveFavorite(CloudAuthUser? user, SavedItem item) {
    if (user == null) {
      return Future<void>.value();
    }
    return _run(() => _repository.saveFavorite(user: user, item: item));
  }

  Future<void> deleteFavorite(CloudAuthUser? user, String favoriteId) {
    if (user == null) {
      return Future<void>.value();
    }
    return _run(
      () => _repository.deleteFavorite(user: user, favoriteId: favoriteId),
    );
  }

  Future<void> _run(Future<CloudActionResult> Function() action) async {
    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();
    final result = await action();
    _isSyncing = false;
    _errorMessage = result.message;
    notifyListeners();
  }
}
