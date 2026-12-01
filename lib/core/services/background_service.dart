import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workmanager/workmanager.dart';

import '../config.dart';
import '../data/repository.dart';
import 'widget_service.dart';

const String kSyncTask = 'fit_boubaker_sync';

bool _coreReady = false;

Future<void> initializeCore() async {
  if (_coreReady) {
    await Repository.instance.init();
    return;
  }

  if (AppConfig.hasFirebase && Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: AppConfig.firebaseApiKey,
        appId: AppConfig.firebaseAppId,
        messagingSenderId: AppConfig.firebaseMessagingSenderId,
        projectId: AppConfig.firebaseProjectId,
      ),
    );
  }

  if (AppConfig.hasSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseKey,
      // Firebase Auth is the identity provider. Supabase receives the Firebase
      // ID token on every request (Third-Party Auth / accessToken callback).
      accessToken: () async {
        final user =
            Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser;
        if (user == null) return null;
        try {
          return await user.getIdToken();
        } catch (e) {
          if (AppConfig.verboseLogs) {
            debugPrint('Firebase getIdToken failed: $e');
          }
          return null;
        }
      },
    );
  }

  _coreReady = true;
  await Repository.instance.init();
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != kSyncTask) return true;
    try {
      await initializeCore();
      final repo = Repository.instance;
      if (!repo.signedIn) return true;
      await repo.sync(force: true);
      final stats = await repo.dashboard();
      await WidgetService.push(stats);
      return true;
    } catch (e) {
      if (AppConfig.verboseLogs) debugPrint('Background sync error: $e');
      return false;
    }
  });
}

class BackgroundService {
  static Future<void> init() async {
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().cancelByUniqueName(kSyncTask);
    await Workmanager().registerPeriodicTask(
      kSyncTask,
      kSyncTask,
      frequency: const Duration(minutes: 30),
      initialDelay: const Duration(minutes: 2),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }
}
