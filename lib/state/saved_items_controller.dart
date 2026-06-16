import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/local/local_saved_repository.dart';
import 'package:ufc_app/data/local/ufc_database.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';

class SavedItemsController extends ChangeNotifier {
  SavedItemsController._(this._repository);

  final LocalSavedRepository _repository;
  final List<SavedReminder> _reminders = <SavedReminder>[];
  final List<SavedItem> _favorites = <SavedItem>[];
  final List<SearchHistoryEntry> _searchHistory = <SearchHistoryEntry>[];
  final List<OfflineCachedItem> _offlineCache = <OfflineCachedItem>[];

  final StreamController<List<SavedReminder>> _remindersController =
      StreamController<List<SavedReminder>>.broadcast();
  final StreamController<List<SavedItem>> _favoritesController =
      StreamController<List<SavedItem>>.broadcast();
  final StreamController<List<SearchHistoryEntry>> _searchHistoryController =
      StreamController<List<SearchHistoryEntry>>.broadcast();
  final StreamController<List<OfflineCachedItem>> _offlineCacheController =
      StreamController<List<OfflineCachedItem>>.broadcast();

  final List<StreamSubscription<Object?>> _subscriptions = [];

  List<SavedReminder> get reminders => List.unmodifiable(_reminders);
  List<SavedItem> get favorites => List.unmodifiable(_favorites);
  List<SearchHistoryEntry> get searchHistory =>
      List.unmodifiable(_searchHistory);
  List<OfflineCachedItem> get offlineCache => List.unmodifiable(_offlineCache);

  Stream<List<SavedReminder>> get remindersStream =>
      _remindersController.stream;
  Stream<List<SavedItem>> get favoritesStream => _favoritesController.stream;
  Stream<List<SearchHistoryEntry>> get searchHistoryStream =>
      _searchHistoryController.stream;
  Stream<List<OfflineCachedItem>> get offlineCacheStream =>
      _offlineCacheController.stream;

  static Future<SavedItemsController> bootstrap({
    LocalSavedRepository? repository,
  }) async {
    final controller = SavedItemsController._(
      repository ?? LocalSavedRepository(UfcDatabase()),
    );
    controller._listenToDatabase();
    return controller;
  }

  void _listenToDatabase() {
    _subscriptions.add(
      _repository.watchReminders().listen((items) {
        _replace(_reminders, items);
        _emitReminders();
        notifyListeners();
      }),
    );
    _subscriptions.add(
      _repository.watchFavorites().listen((items) {
        _replace(_favorites, items);
        _emitFavorites();
        notifyListeners();
      }),
    );
    _subscriptions.add(
      _repository.watchSearchHistory().listen((items) {
        _replace(_searchHistory, items);
        _emitSearchHistory();
      }),
    );
    _subscriptions.add(
      _repository.watchOfflineCache().listen((items) {
        _replace(_offlineCache, items);
        _emitOfflineCache();
      }),
    );
  }

  Future<void> addReminder(SavedReminder reminder) {
    return _repository.saveReminder(reminder);
  }

  Future<void> updateReminder(SavedReminder reminder) {
    return _repository.saveReminder(reminder);
  }

  Future<void> removeReminder(String id) {
    return _repository.deleteReminder(id);
  }

  bool hasReminderForEvent(String eventSlug) {
    return _reminders.any((item) => item.eventSlug == eventSlug);
  }

  SavedReminder? reminderForEvent(String eventSlug) {
    for (final reminder in _reminders) {
      if (reminder.eventSlug == eventSlug) {
        return reminder;
      }
    }
    return null;
  }

  Future<void> saveFavorite(SavedItem item) {
    return _repository.saveFavorite(item);
  }

  Future<void> removeFavorite(String id) {
    return _repository.deleteFavorite(id);
  }

  Future<void> toggleFavorite(SavedItem item) async {
    if (await _repository.isFavorite(item.id)) {
      await _repository.deleteFavorite(item.id);
    } else {
      await _repository.saveFavorite(item);
    }
  }

  bool isFavorite(String id) {
    return _favorites.any((item) => item.id == id);
  }

  Future<void> addSearchHistory(String query, String type) {
    return _repository.addSearchHistory(query, type);
  }

  Future<void> removeSearchHistory(String id) {
    return _repository.deleteSearchHistory(id);
  }

  Future<void> clearSearchHistory() {
    return _repository.clearSearchHistory();
  }

  Future<void> saveOfflineCache(OfflineCachedItem item) {
    return _repository.upsertOfflineCache(item);
  }

  void _emitReminders() {
    if (!_remindersController.isClosed) {
      _remindersController.sink.add(reminders);
    }
  }

  void _emitFavorites() {
    if (!_favoritesController.isClosed) {
      _favoritesController.sink.add(favorites);
    }
  }

  void _emitSearchHistory() {
    if (!_searchHistoryController.isClosed) {
      _searchHistoryController.sink.add(searchHistory);
    }
  }

  void _emitOfflineCache() {
    if (!_offlineCacheController.isClosed) {
      _offlineCacheController.sink.add(offlineCache);
    }
  }

  void _replace<T>(List<T> target, List<T> source) {
    target
      ..clear()
      ..addAll(source);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _remindersController.close();
    _favoritesController.close();
    _searchHistoryController.close();
    _offlineCacheController.close();
    _repository.close();
    super.dispose();
  }
}
