import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config.dart';
import 'core/data/repository.dart';
import 'core/l10n/settings_controller.dart';
import 'core/services/background_service.dart';
import 'core/services/lock_service.dart';
import 'core/services/push_service.dart';
import 'features/auth/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  for (final l in ['ar', 'fr', 'en']) {
    await initializeDateFormatting(l);
  }

  // Never let one failing subsystem keep the app from opening.
  await _safe('core', initializeCore);
  await _safe('push', PushService.init);
  if (!kIsWeb) await _safe('background', BackgroundService.init);

  final settings = SettingsController();
  await _safe('settings', settings.load);
  final lock = LockService.instance;
  await _safe('lock', lock.load);
  final auth = AuthController();
  await _safe('auth', auth.init);

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: lock),
      ChangeNotifierProvider.value(value: Repository.instance),
    ],
    child: const FitApp(),
  ));
}

Future<void> _safe(String label, Future<void> Function() task) async {
  try {
    await task();
  } catch (e) {
    if (AppConfig.verboseLogs) debugPrint('Init $label failed: $e');
  }
}
