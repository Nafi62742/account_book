import 'dart:async';

import 'package:vault_quest/data/local/local_database.dart';

class Auth {
  static final StreamController<LocalUser?> _authController =
      StreamController<LocalUser?>.broadcast();

  LocalUser? get currentUser => LocalDatabase.instance.currentUser;

  Stream<LocalUser?> get authStateChanges async* {
    await LocalDatabase.instance.init();
    yield LocalDatabase.instance.currentUser;
    yield* _authController.stream;
  }

  Future<void> signInWithEmailAndPass({
    required String email,
    required String pass,
  }) async {
    final user = await LocalDatabase.instance.signIn(email, pass);
    _authController.add(user);
  }

  Future<void> createUserWithEmailAndPass({
    required String email,
    required String pass,
    String fullName = 'Vault Explorer',
    String dob = '',
  }) async {
    final user = await LocalDatabase.instance.register(
      email: email,
      password: pass,
      fullName: fullName,
      dob: dob,
    );
    _authController.add(user);
  }

  Future<void> signOut() async {
    await LocalDatabase.instance.signOut();
    _authController.add(null);
  }
}
