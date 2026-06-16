import 'package:firebase_auth/firebase_auth.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/remote/firebase_bootstrap.dart';

class FirebaseAuthRepository {
  Future<bool> ensureConfigured() => FirebaseBootstrap.ensureConfigured();

  Stream<CloudAuthUser?> authStateChanges() async* {
    if (!await ensureConfigured()) {
      yield null;
      return;
    }
    yield* FirebaseAuth.instance.authStateChanges().map(_mapUser);
  }

  Future<CloudActionResult> signIn(String email, String password) async {
    if (!await ensureConfigured()) {
      return const CloudActionResult.failure(
        'Firebase is not configured. Run flutterfire configure first.',
      );
    }
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return const CloudActionResult.success();
    } on FirebaseAuthException catch (error) {
      return CloudActionResult.failure(error.message ?? error.code);
    } on Object catch (error) {
      return CloudActionResult.failure('$error');
    }
  }

  Future<CloudActionResult> register(
    String email,
    String password,
    String displayName,
  ) async {
    if (!await ensureConfigured()) {
      return const CloudActionResult.failure(
        'Firebase is not configured. Run flutterfire configure first.',
      );
    }
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
      await credential.user?.updateDisplayName(displayName.trim());
      return const CloudActionResult.success();
    } on FirebaseAuthException catch (error) {
      return CloudActionResult.failure(error.message ?? error.code);
    } on Object catch (error) {
      return CloudActionResult.failure('$error');
    }
  }

  Future<void> signOut() async {
    if (!await ensureConfigured()) {
      return;
    }
    await FirebaseAuth.instance.signOut();
  }

  CloudAuthUser? _mapUser(User? user) {
    if (user == null) {
      return null;
    }
    return CloudAuthUser(
      uid: user.uid,
      email: user.email ?? 'unknown@ufc.local',
      displayName: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : user.email ?? 'UFC fan',
    );
  }
}
