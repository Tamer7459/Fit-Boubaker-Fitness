import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

class LockService extends ChangeNotifier {
  static final LockService instance = LockService._();
  LockService._();

  static const _key = 'biometric_lock';
  final LocalAuthentication _auth = LocalAuthentication();

  bool enabled = false;
  bool unlocked = false;

  Future<void> load() async {
    enabled = (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    unlocked = !enabled;
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    enabled = value;
    unlocked = !value;
    await (await SharedPreferences.getInstance()).setBool(_key, value);
    notifyListeners();
  }

  Future<void> unlock(String reason) async {
    if (!enabled) {
      unlocked = true;
      notifyListeners();
      return;
    }
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      unlocked = ok;
    } catch (e) {
      unlocked = false;
      if (AppConfig.verboseLogs) debugPrint('Biometric error: $e');
    }
    notifyListeners();
  }

  void relock() {
    if (enabled) {
      unlocked = false;
      notifyListeners();
    }
  }
}
