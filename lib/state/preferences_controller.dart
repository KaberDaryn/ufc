import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ufc_app/data/local/app_preferences_store.dart';
import 'package:ufc_app/data/models/content_models.dart';

class PreferencesController extends ChangeNotifier {
  PreferencesController._(this._store, this._state);
  static const _maxRecentSearches = 10;

  final AppPreferencesStore _store;
  AppPreferences _state;
  final StreamController<List<String>> _recentSearchesController =
      StreamController<List<String>>.broadcast();

  AppPreferences get state => _state;
  Stream<List<String>> get recentSearchesStream =>
      _recentSearchesController.stream;

  static Future<PreferencesController> bootstrap() async {
    final store = await AppPreferencesStore.bootstrap();
    final controller = PreferencesController._(store, store.load());
    controller._emitRecentSearches();
    return controller;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _state = _state.copyWith(themeMode: mode);
    await _persist();
  }

  Future<void> setAccent(AppAccent accent) async {
    _state = _state.copyWith(accent: accent);
    await _persist();
  }

  Future<void> setCompactCards(bool value) async {
    _state = _state.copyWith(compactCards: value);
    await _persist();
  }

  Future<void> setSelectedTabIndex(int index) async {
    final normalized = index.clamp(0, 2);
    if (_state.selectedTabIndex == normalized) {
      return;
    }
    _state = _state.copyWith(selectedTabIndex: normalized);
    await _persist(notify: false);
  }

  Future<void> addRecentSearch(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) {
      return;
    }
    final withoutDuplicates = [
      normalized,
      ..._state.recentSearches.where(
        (item) => item.toLowerCase() != normalized.toLowerCase(),
      ),
    ];
    _state = _state.copyWith(
      recentSearches: withoutDuplicates.take(_maxRecentSearches).toList(),
    );
    await _persist(notify: false);
  }

  Future<void> removeRecentSearch(String query) async {
    final updated = _state.recentSearches
        .where((item) => item.toLowerCase() != query.toLowerCase())
        .toList(growable: false);
    if (updated.length == _state.recentSearches.length) {
      return;
    }
    _state = _state.copyWith(recentSearches: updated);
    await _persist(notify: false);
  }

  Future<void> clearRecentSearches() async {
    if (_state.recentSearches.isEmpty) {
      return;
    }
    _state = _state.copyWith(recentSearches: const []);
    await _persist(notify: false);
  }

  Future<void> _persist({bool notify = true}) async {
    await _store.save(_state);
    _emitRecentSearches();
    if (notify) {
      notifyListeners();
    }
  }

  void _emitRecentSearches() {
    if (_recentSearchesController.isClosed) {
      return;
    }
    _recentSearchesController.sink.add(
      List.unmodifiable(_state.recentSearches),
    );
  }

  @override
  void dispose() {
    _recentSearchesController.close();
    super.dispose();
  }
}
