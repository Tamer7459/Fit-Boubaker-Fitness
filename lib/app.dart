import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/data/repository.dart';
import 'core/l10n/settings_controller.dart';
import 'core/theme/colors.dart';
import 'core/services/lock_service.dart';
import 'core/theme/theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/shell.dart';
import 'widgets/animated_press_button.dart';
import 'widgets/app_background.dart';
import 'widgets/glass_card.dart';

class FitApp extends StatefulWidget {
  const FitApp({super.key});

  @override
  State<FitApp> createState() => _FitAppState();
}

class _FitAppState extends State<FitApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      context.read<LockService>().relock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final auth = context.watch<AuthController>();
    final lock = context.watch<LockService>();
    final repo = context.watch<Repository>();

    return Directionality(
      textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: MaterialApp(
        title: 'Fit-Boubaker Fitness',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(arabic: s.isRtl),
        darkTheme: AppTheme.dark(arabic: s.isRtl),
        themeMode: s.themeMode,
        locale: s.locale,
        supportedLocales: const [Locale('ar'), Locale('fr'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Stack(children: [
          if (!auth.ready)
            const Scaffold(body: Center(child: CircularProgressIndicator()))
          else if (auth.loggedIn)
            const Shell()
          else
            const LoginScreen(),
          if (auth.loggedIn && !lock.unlocked) const _LockScreen(),
          if (auth.loggedIn && !repo.onlineNotifier.value)
            const _OfflineBanner(),
        ]),
      ),
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen();

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<LockService>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Center(
          child: GlassCard(
            padding: const EdgeInsets.all(30),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  gradient: Brand.gradient(context),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.fingerprint,
                    size: 42, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(context.t('unlockApp'),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              AnimatedPressButtonIcon(
                onPressed: () => lock.unlock(context.t('unlockReason')),
                height: 52,
                icon: const Icon(Icons.lock_open_rounded, size: 20),
                label: Text(context.t('unlock')),
                gradient: Brand.gradient(context),
                foregroundColor: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<Repository>();
    if (repo.onlineNotifier.value) return const SizedBox.shrink();
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.warning,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${context.t('offline')} • ${repo.pendingCount.value} ${context.t('pending')}',
              style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                  fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }
}
