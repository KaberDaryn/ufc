import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';

/// Small local persistence facade used by the app and tests.
///
/// It keeps the same public purpose as the previous local database layer but does
/// not depend on generated files at runtime. The default constructor persists a
/// JSON snapshot in the application support directory; [UfcDatabase.memory] is
/// deterministic for tests.
class UfcDatabase {
  UfcDatabase() : _memoryOnly = false;

  UfcDatabase.memory() : _memoryOnly = true, _loaded = true;

  final bool _memoryOnly;
  bool _loaded = false;
  File? _file;

  final Map<String, SavedReminder> _reminders = <String, SavedReminder>{};
  final Map<String, SavedItem> _favorites = <String, SavedItem>{};
  final Map<String, SearchHistoryEntry> _searches =
      <String, SearchHistoryEntry>{};
  final Map<String, OfflineCachedItem> _cache = <String, OfflineCachedItem>{};

  final StreamController<List<SavedReminder>> _reminderStream =
      StreamController<List<SavedReminder>>.broadcast();
  final StreamController<List<SavedItem>> _favoriteStream =
      StreamController<List<SavedItem>>.broadcast();
  final StreamController<List<SearchHistoryEntry>> _searchStream =
      StreamController<List<SearchHistoryEntry>>.broadcast();
  final StreamController<List<OfflineCachedItem>> _cacheStream =
      StreamController<List<OfflineCachedItem>>.broadcast();

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;

    if (_memoryOnly) return;
    final directory = await getApplicationSupportDirectory();
    _file = File(p.join(directory.path, 'ufc_app_local_store.json'));
    if (!await _file!.exists()) return;

    try {
      final decoded = jsonDecode(await _file!.readAsString());
      if (decoded is! Map<String, dynamic>) return;

      for (final item in _listOfMaps(decoded['reminders'])) {
        final reminder = SavedReminder.fromJson(item);
        _reminders[reminder.id] = reminder;
      }
      for (final item in _listOfMaps(decoded['favorites'])) {
        final favorite = _savedItemFromJson(item);
        _favorites[favorite.id] = favorite;
      }
      for (final item in _listOfMaps(decoded['searchHistory'])) {
        final search = _searchHistoryEntryFromJson(item);
        _searches[search.id] = search;
      }
      for (final item in _listOfMaps(decoded['offlineCache'])) {
        final cachedItem = _offlineCachedItemFromJson(item);
        _cache[cachedItem.id] = cachedItem;
      }
    } on Object {
      _reminders.clear();
      _favorites.clear();
      _searches.clear();
      _cache.clear();
    }
  }

  List<Map<String, dynamic>> _listOfMaps(Object? value) {
    if (value is! List) return const <Map<String, dynamic>>[];
    return value.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<void> _persist() async {
    if (_memoryOnly) return;
    await _ensureLoaded();
    final file = _file;
    if (file == null) return;
    await file.parent.create(recursive: true);
    final payload = <String, dynamic>{
      'reminders': _reminders.values.map((item) => item.toJson()).toList(),
      'favorites': _favorites.values.map(_savedItemToJson).toList(),
      'searchHistory': _searches.values.map(_searchHistoryEntryToJson).toList(),
      'offlineCache': _cache.values.map(_offlineCachedItemToJson).toList(),
    };
    await file.writeAsString(jsonEncode(payload));
  }

  Stream<List<SavedReminder>> watchReminders() async* {
    yield await loadReminders();
    yield* _reminderStream.stream;
  }

  Future<List<SavedReminder>> loadReminders() async {
    await _ensureLoaded();
    final items = _reminders.values.toList(growable: false)
      ..sort((a, b) => a.remindAt.compareTo(b.remindAt));
    return items;
  }

  Future<void> saveReminder(SavedReminder reminder) async {
    await _ensureLoaded();
    _reminders[reminder.id] = reminder;
    await _persist();
    _emitReminders();
  }

  Future<void> deleteReminder(String id) async {
    await _ensureLoaded();
    _reminders.remove(id);
    await _persist();
    _emitReminders();
  }

  Stream<List<SavedItem>> watchFavorites() async* {
    yield await loadFavorites();
    yield* _favoriteStream.stream;
  }

  Future<List<SavedItem>> loadFavorites() async {
    await _ensureLoaded();
    final items = _favorites.values.toList(growable: false)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> saveFavorite(SavedItem item) async {
    await _ensureLoaded();
    _favorites[item.id] = item;
    await _persist();
    _emitFavorites();
  }

  Future<void> deleteFavorite(String id) async {
    await _ensureLoaded();
    _favorites.remove(id);
    await _persist();
    _emitFavorites();
  }

  Future<bool> isFavorite(String id) async {
    await _ensureLoaded();
    return _favorites.containsKey(id);
  }

  Stream<List<SearchHistoryEntry>> watchSearchHistory() async* {
    yield await loadSearchHistory();
    yield* _searchStream.stream;
  }

  Future<List<SearchHistoryEntry>> loadSearchHistory() async {
    await _ensureLoaded();
    final items = _searches.values.toList(growable: false)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> addSearchHistory(String query, String type) async {
    await _ensureLoaded();
    final normalized = query.trim();
    if (normalized.isEmpty) return;
    _searches.removeWhere(
      (_, value) => value.query.toLowerCase() == normalized.toLowerCase(),
    );
    final now = DateTime.now();
    final item = SearchHistoryEntry(
      id: 'search:${now.microsecondsSinceEpoch}',
      query: normalized,
      type: type,
      createdAt: now,
    );
    _searches[item.id] = item;
    await _persist();
    _emitSearches();
  }

  Future<void> deleteSearchHistory(String id) async {
    await _ensureLoaded();
    _searches.remove(id);
    await _persist();
    _emitSearches();
  }

  Future<void> clearSearchHistory() async {
    await _ensureLoaded();
    _searches.clear();
    await _persist();
    _emitSearches();
  }

  Stream<List<OfflineCachedItem>> watchOfflineCache() async* {
    yield await loadOfflineCache();
    yield* _cacheStream.stream;
  }

  Future<List<OfflineCachedItem>> loadOfflineCache() async {
    await _ensureLoaded();
    final items = _cache.values.toList(growable: false)
      ..sort((a, b) => b.cachedAt.compareTo(a.cachedAt));
    return items;
  }

  Future<void> upsertOfflineCache(OfflineCachedItem item) async {
    await _ensureLoaded();
    _cache[item.id] = item;
    await _persist();
    _emitCache();
  }

  Future<void> close() async {
    await _reminderStream.close();
    await _favoriteStream.close();
    await _searchStream.close();
    await _cacheStream.close();
  }

  void _emitReminders() {
    if (!_reminderStream.isClosed) {
      _reminderStream.add(loadRemindersSync());
    }
  }

  void _emitFavorites() {
    if (!_favoriteStream.isClosed) {
      _favoriteStream.add(loadFavoritesSync());
    }
  }

  void _emitSearches() {
    if (!_searchStream.isClosed) {
      _searchStream.add(loadSearchHistorySync());
    }
  }

  void _emitCache() {
    if (!_cacheStream.isClosed) {
      _cacheStream.add(loadOfflineCacheSync());
    }
  }

  List<SavedReminder> loadRemindersSync() {
    final items = _reminders.values.toList(growable: false)
      ..sort((a, b) => a.remindAt.compareTo(b.remindAt));
    return items;
  }

  List<SavedItem> loadFavoritesSync() {
    final items = _favorites.values.toList(growable: false)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  List<SearchHistoryEntry> loadSearchHistorySync() {
    final items = _searches.values.toList(growable: false)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  List<OfflineCachedItem> loadOfflineCacheSync() {
    final items = _cache.values.toList(growable: false)
      ..sort((a, b) => b.cachedAt.compareTo(a.cachedAt));
    return items;
  }
}

SavedItem _savedItemFromJson(Map<String, dynamic> json) => SavedItem(
  id: json['id'] as String,
  itemType: json['itemType'] as String,
  slug: json['slug'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  imageUrl: json['imageUrl'] as String?,
  sourceUrl: json['sourceUrl'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _savedItemToJson(SavedItem item) => <String, dynamic>{
  'id': item.id,
  'itemType': item.itemType,
  'slug': item.slug,
  'title': item.title,
  'subtitle': item.subtitle,
  'imageUrl': item.imageUrl,
  'sourceUrl': item.sourceUrl,
  'createdAt': item.createdAt.toIso8601String(),
};

SearchHistoryEntry _searchHistoryEntryFromJson(Map<String, dynamic> json) =>
    SearchHistoryEntry(
      id: json['id'] as String,
      query: json['query'] as String,
      type: json['type'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _searchHistoryEntryToJson(SearchHistoryEntry item) =>
    <String, dynamic>{
      'id': item.id,
      'query': item.query,
      'type': item.type,
      'createdAt': item.createdAt.toIso8601String(),
    };

OfflineCachedItem _offlineCachedItemFromJson(Map<String, dynamic> json) =>
    OfflineCachedItem(
      id: json['id'] as String,
      itemType: json['itemType'] as String,
      slug: json['slug'] as String,
      payloadJson: json['payloadJson'] as String,
      cachedAt: DateTime.parse(json['cachedAt'] as String),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
    );

Map<String, dynamic> _offlineCachedItemToJson(OfflineCachedItem item) =>
    <String, dynamic>{
      'id': item.id,
      'itemType': item.itemType,
      'slug': item.slug,
      'payloadJson': item.payloadJson,
      'cachedAt': item.cachedAt.toIso8601String(),
      'expiresAt': item.expiresAt?.toIso8601String(),
    };
