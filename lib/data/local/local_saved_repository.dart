import 'package:ufc_app/data/local/ufc_database.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';

class LocalSavedRepository {
  LocalSavedRepository(this._database);

  final UfcDatabase _database;

  Stream<List<SavedReminder>> watchReminders() => _database.watchReminders();

  Future<List<SavedReminder>> loadReminders() => _database.loadReminders();

  Future<void> saveReminder(SavedReminder reminder) =>
      _database.saveReminder(reminder);

  Future<void> deleteReminder(String id) => _database.deleteReminder(id);

  Stream<List<SavedItem>> watchFavorites() => _database.watchFavorites();

  Future<List<SavedItem>> loadFavorites() => _database.loadFavorites();

  Future<void> saveFavorite(SavedItem item) => _database.saveFavorite(item);

  Future<void> deleteFavorite(String id) => _database.deleteFavorite(id);

  Future<bool> isFavorite(String id) => _database.isFavorite(id);

  Stream<List<SearchHistoryEntry>> watchSearchHistory() =>
      _database.watchSearchHistory();

  Future<List<SearchHistoryEntry>> loadSearchHistory() =>
      _database.loadSearchHistory();

  Future<void> addSearchHistory(String query, String type) =>
      _database.addSearchHistory(query, type);

  Future<void> deleteSearchHistory(String id) =>
      _database.deleteSearchHistory(id);

  Future<void> clearSearchHistory() => _database.clearSearchHistory();

  Stream<List<OfflineCachedItem>> watchOfflineCache() =>
      _database.watchOfflineCache();

  Future<void> upsertOfflineCache(OfflineCachedItem item) =>
      _database.upsertOfflineCache(item);

  Future<void> close() => _database.close();
}
