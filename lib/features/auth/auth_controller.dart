import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/config.dart';
import '../../core/data/repository.dart';

class AuthController extends ChangeNotifier {
  bool loading = false, ready = false;
  String? error;
  StreamSubscription<User?>? _sub;
  bool _googleInitialized = false;

  AuthController() {
    if (AppConfig.hasFirebase) {
      _sub = FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          Repository.instance.sync(force: true);
        }
        notifyListeners();
      });
    }
  }

  FirebaseAuth get _auth => FirebaseAuth.instance;
  User? get user => AppConfig.hasFirebase ? _auth.currentUser : null;
  bool get loggedIn => user != null;

  Future<void> init() async {
    await Repository.instance.init();
    ready = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await Repository.instance.signIn(
        email: email.trim(),
        password: password,
      );
      return true;
    } catch (e) {
      error = _message(e);
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final google = GoogleSignIn.instance;
      if (!_googleInitialized) {
        if (AppConfig.googleServerClientId.isEmpty) {
          error = 'تسجيل الدخول بجوجل غير مهيأ بعد. أضف معرف تطبيق جوجل للويب.';
          return false;
        }
        await google.initialize(
          serverClientId: AppConfig.googleServerClientId,
        );
        _googleInitialized = true;
      }

      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-google-id-token',
          message:
              'Google did not return an idToken. Check GOOGLE_SERVER_CLIENT_ID.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await _auth.signInWithCredential(credential);
      await Repository.instance.onSignedIn();
      return true;
    } catch (e) {
      error = _message(e);
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await Repository.instance.signOut();
    } catch (e) {
      if (AppConfig.verboseLogs) debugPrint('Logout error: $e');
    }
    notifyListeners();
  }

  Future<void> changePassword(String current, String next) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw StateError('Not signed in');
    final email = currentUser.email;
    if (email == null || email.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-email',
        message: 'Current account has no email/password credential',
      );
    }
    await currentUser.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: current),
    );
    await currentUser.updatePassword(next);
  }

  String _message(Object e) {
    if (e is FirebaseAuthException) return e.message ?? e.code;
    if (e is GoogleSignInException) return e.description ?? e.code.name;
    return e.toString();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
