import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:ufc_app/data/models/content_models.dart';

class SavedRemindersStore {
  SavedRemindersStore(this._preferences);

  static const storageKey = 'saved_reminders';

  final SharedPreferences _preferences;

  static Future<SavedRemindersStore> bootstrap() async {
    return SavedRemindersStore(await SharedPreferences.getInstance());
  }

  List<SavedReminder> load() {
    final rawValue = _preferences.getString(storageKey);
    if (rawValue == null) {
      return <SavedReminder>[];
    }
    try {
      return (jsonDecode(rawValue) as List<dynamic>)
          .map((item) => SavedReminder.fromJson(item as Map<String, dynamic>))
          .toList(growable: true);
    } on Object {
      return <SavedReminder>[];
    }
  }

  Future<void> save(List<SavedReminder> reminders) async {
    final encoded = jsonEncode(
      reminders.map((item) => item.toJson()).toList(growable: false),
    );
    await _preferences.setString(storageKey, encoded);
  }
}
