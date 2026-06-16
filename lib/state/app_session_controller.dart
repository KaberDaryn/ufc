import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/local/user_setup_store.dart';
import 'package:ufc_app/data/models/content_models.dart';

class AppSessionController extends ChangeNotifier {
  AppSessionController._(this._store, this._setup);

  final UserSetupStore _store;
  UserSetup? _setup;

  UserSetup? get setup => _setup;

  bool get hasSetup => _setup != null;

  static Future<AppSessionController> bootstrap() async {
    final store = await UserSetupStore.bootstrap();
    return AppSessionController._(store, store.load());
  }

  Future<void> saveSetup(UserSetup setup) async {
    _setup = setup;
    await _store.save(setup);
    notifyListeners();
  }

  Future<void> clearSetup() async {
    _setup = null;
    await _store.clear();
    notifyListeners();
  }
}
