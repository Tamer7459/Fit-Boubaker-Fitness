import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/services/lock_service.dart';
import '../../core/theme/colors.dart';
import '../../widgets/animated_press_button.dart';
import '../../widgets/app_background.dart';
import '../../widgets/glass_card.dart';
import '../alerts/alerts_screen.dart';
import '../auth/auth_controller.dart';
import '../home/home_screen.dart';
import '../members/members_screen.dart';
import '../revenue/revenue_screen.dart';
import '../sessions/sessions_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      const MembersScreen(),
      const SessionsScreen(),
      const RevenueScreen(),
      const AlertsScreen(),
      const _Settings(),
    ];
    const items = [
      (Icons.grid_view_rounded, 'nav_home'),
      (Icons.groups_2_rounded, 'nav_members'),
      (Icons.calendar_month_rounded, 'sessions'),
      (Icons.insights_rounded, 'nav_revenue'),
      (Icons.notifications_rounded, 'nav_alerts'),
      (Icons.tune_rounded, 'nav_settings'),
    ];
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: IndexedStack(index: _i, children: pages),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: dark
                    ? AppColors.cardHigh.withValues(alpha: .84)
                    : Colors.white.withValues(alpha: .88),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: dark
                      ? AppColors.borderDark
                      : Colors.white.withValues(alpha: .95),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? .30 : .08),
                    blurRadius: 26,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  for (var n = 0; n < items.length; n++)
                    Expanded(child: _navItem(n, items[n].$1)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int n, IconData icon) {
    final active = _i == n;
    return InkResponse(
      onTap: () => setState(() => _i = n),
      radius: 30,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: active ? Brand.gradient(context) : null,
            borderRadius: BorderRadius.circular(16),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Brand.primary(context).withValues(alpha: .38),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 23,
            color: active ? Colors.white : AppColors.textLow,
          ),
        ),
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final repo = context.watch<Repository>();
    final lock = context.watch<LockService>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 56, 18, 130),
      children: [
        Text(context.t('nav_settings'),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('Fit-Boubaker Fitness',
            style: TextStyle(
                color: dark ? AppColors.textMid : AppColors.textLow,
                fontSize: 13)),
        const SizedBox(height: 20),
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: context.read<AuthController>().user?.photoURL != null
                  ? NetworkImage(context.read<AuthController>().user!.photoURL!)
                  : const AssetImage('assets/logo/badge.png') as ImageProvider,
              backgroundColor: Brand.primary(context).withValues(alpha: .15),
              child: context.read<AuthController>().user?.photoURL == null
                  ? const Icon(Icons.person_rounded, size: 26, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Fit-Boubaker Fitness',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 17)),
                    const SizedBox(height: 2),
                    Text(context.read<AuthController>().user?.email ?? '',
                        style: const TextStyle(
                            color: AppColors.textMid, fontSize: 12)),
                  ]),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        _label(context.t('language')),
        const SizedBox(height: 8),
        GlassCard(
          padding: const EdgeInsets.all(8),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ar', label: Text('العربية')),
              ButtonSegment(value: 'fr', label: Text('Français')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {s.lang},
            showSelectedIcon: false,
            onSelectionChanged: (v) => s.setLang(v.first),
          ),
        ),
        const SizedBox(height: 18),
        _label(context.t('theme')),
        const SizedBox(height: 8),
        GlassCard(
          padding: const EdgeInsets.all(8),
          child: SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_rounded, size: 18),
                  label: Text(context.t('light'))),
              ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_rounded, size: 18),
                  label: Text(context.t('dark'))),
            ],
            selected: {s.themeMode},
            showSelectedIcon: false,
            onSelectionChanged: (v) => s.setTheme(v.first),
          ),
        ),
        const SizedBox(height: 18),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(children: [
            SwitchListTile(
              title: Text(context.t('biometricLock')),
              secondary: Icon(Icons.fingerprint, color: Brand.primary(context)),
              value: lock.enabled,
              onChanged: (v) => lock.setEnabled(v),
            ),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            ListTile(
              leading: Icon(Icons.cloud_sync, color: Brand.primary(context)),
              title: Text(context.t('syncNow')),
              subtitle:
                  Text('${repo.pendingCount.value} ${context.t('pending')}'),
              trailing:
                  const Icon(Icons.chevron_right, color: AppColors.textLow),
              onTap: () async {
                await repo.sync(force: true);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.t('synced'))));
                }
              },
            ),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            ListTile(
              leading: Icon(Icons.lock_outline, color: Brand.primary(context)),
              title: Text(context.t('changePassword')),
              trailing:
                  const Icon(Icons.chevron_right, color: AppColors.textLow),
              onTap: () => _changePassword(context),
            ),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            ListTile(
              leading: Icon(Icons.notifications_active_outlined,
                  color: Brand.primary(context)),
              title: Text(context.t('sendTestNotification')),
              trailing:
                  const Icon(Icons.chevron_right, color: AppColors.textLow),
              onTap: () async {
                try {
                  await repo.sendPush(
                    title: context.t('testNotificationTitle'),
                    body: context.t('testNotificationBody'),
                    data: {'type': 'test'},
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(context.t('testNotificationSent'))));
                  }
                } catch (e) {
                  if (context.mounted) {
                    final message = e.toString();
                    final friendly =
                        message.contains('404') || message.contains('NOT_FOUND')
                            ? context.t('functionNotFound')
                            : message.contains('Unauthorized') ||
                                    message.contains('401')
                                ? context.t('functionUnauthorized')
                                : message;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(friendly)));
                  }
                }
              },
            ),
          ]),
        ),
        const SizedBox(height: 26),
        AnimatedPressButtonOutlined(
          onPressed: () => context.read<AuthController>().logout(),
          height: 54,
          borderRadius: BorderRadius.circular(16),
          borderColor: AppColors.danger,
          foregroundColor: AppColors.danger,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout, size: 20),
              const SizedBox(width: 10),
              Text(context.t('logout')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
            color: AppColors.textMid,
            fontWeight: FontWeight.w700,
            fontSize: 13),
      );
}

Future<void> _changePassword(BuildContext context) async {
  final form = GlobalKey<FormState>();
  final current = TextEditingController();
  final next = TextEditingController();
  var busy = false;
  String? error;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(context.t('changePassword')),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: current,
                obscureText: true,
                decoration:
                    InputDecoration(labelText: context.t('currentPassword')),
                validator: (v) =>
                    (v == null || v.isEmpty) ? context.t('required') : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: next,
                obscureText: true,
                decoration:
                    InputDecoration(labelText: context.t('newPassword')),
                validator: (v) =>
                    (v == null || v.length < 6) ? context.t('required') : null,
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, style: const TextStyle(color: AppColors.danger)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(dialogContext),
            child: Text(context.t('cancel')),
          ),
          FilledButton(
            onPressed: busy
                ? null
                : () async {
                    if (!form.currentState!.validate()) return;
                    setState(() {
                      busy = true;
                      error = null;
                    });
                    try {
                      await context
                          .read<AuthController>()
                          .changePassword(current.text, next.text);
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(context.t('passwordChanged'))));
                      }
                    } catch (e) {
                      setState(() => error = e.toString());
                    } finally {
                      if (dialogContext.mounted) {
                        setState(() => busy = false);
                      }
                    }
                  },
            child: Text(context.t('save')),
          ),
        ],
      ),
    ),
  );
  current.dispose();
  next.dispose();
}
