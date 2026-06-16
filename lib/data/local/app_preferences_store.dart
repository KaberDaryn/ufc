import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:ufc_app/data/models/content_models.dart';

class AppPreferencesStore {
  AppPreferencesStore(this._preferences);

  static const storageKey = 'app_preferences';

  final SharedPreferences _preferences;

  static Future<AppPreferencesStore> bootstrap() async {
    return AppPreferencesStore(await SharedPreferences.getInstance());
  }

  AppPreferences load() {
    final rawValue = _preferences.getString(storageKey);
    if (rawValue == null) {
      return AppPreferences.initial();
    }
    try {
      return AppPreferences.fromJson(
        jsonDecode(rawValue) as Map<String, dynamic>,
      );
    } on Object {
      return AppPreferences.initial();
    }
  }

  Future<void> save(AppPreferences preferences) async {
    await _preferences.setString(storageKey, jsonEncode(preferences.toJson()));
  }
}
