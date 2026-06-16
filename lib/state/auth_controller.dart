import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/remote/firebase_auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository) {
    _subscription = _repository.authStateChanges().listen((user) {
      _user = user;
      _isConfigured = user != null || _isConfigured;
      notifyListeners();
    });
    _probeConfiguration();
  }

  final FirebaseAuthRepository _repository;
  StreamSubscription<CloudAuthUser?>? _subscription;

  CloudAuthUser? _user;
  bool _isLoading = false;
  bool _isConfigured = false;
  String? _errorMessage;

  CloudAuthUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isConfigured => _isConfigured;
  String? get errorMessage => _errorMessage;
  bool get isSignedIn => _user != null;

  Future<void> _probeConfiguration() async {
    _isConfigured = await _repository.ensureConfigured();
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    await _run(() => _repository.signIn(email, password));
  }

  Future<void> register(
    String email,
    String password,
    String displayName,
  ) async {
    await _run(() => _repository.register(email, password, displayName));
  }

  Future<void> signOut() async {
    await _repository.signOut();
  }

  Future<void> _run(Future<CloudActionResult> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final result = await action();
    _isLoading = false;
    _errorMessage = result.message;
    _isConfigured = result.isSuccess || _isConfigured;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
