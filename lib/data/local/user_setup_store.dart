import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:ufc_app/data/models/content_models.dart';

class UserSetupStore {
  UserSetupStore(this._preferences);

  static const storageKey = 'user_setup';

  final SharedPreferences _preferences;

  static Future<UserSetupStore> bootstrap() async {
    return UserSetupStore(await SharedPreferences.getInstance());
  }

  UserSetup? load() {
    final rawValue = _preferences.getString(storageKey);
    if (rawValue == null) {
      return null;
    }
    return UserSetup.fromJson(jsonDecode(rawValue) as Map<String, dynamic>);
  }

  Future<void> save(UserSetup setup) async {
    await _preferences.setString(storageKey, jsonEncode(setup.toJson()));
  }

  Future<void> clear() async {
    await _preferences.remove(storageKey);
  }
}
