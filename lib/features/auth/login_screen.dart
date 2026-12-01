import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/settings_controller.dart';
import '../../core/theme/colors.dart';
import '../../widgets/animated_press_button.dart';
import 'auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        // Full photo background.
        Positioned.fill(
          child: Image.asset(
            'assets/photo.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        // Soft scrim: darker at the edges, lighter in the middle so the
        // person stays visible behind the centered login block.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.05,
                colors: [
                  Colors.black.withValues(alpha: .18),
                  Colors.black.withValues(alpha: .55),
                  Colors.black.withValues(alpha: .88),
                ],
                stops: const [0, .62, 1],
              ),
            ),
          ),
        ),
        Positioned(
          top: -120,
          right: -80,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                AppColors.mint.withValues(alpha: .24),
                Colors.transparent,
              ]),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/photo.jpg',
                      fit: BoxFit.cover,
                      width: 104,
                      height: 104,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  context.t('appName'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                            color: Colors.black54,
                            blurRadius: 14,
                            offset: Offset(0, 3)),
                      ]),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 52,
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: Brand.gradient(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 30),
                if (auth.error != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: .22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.danger.withValues(alpha: .5)),
                    ),
                    child: Text(auth.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xFFFFD4CF), fontSize: 12.5)),
                  ),
                  const SizedBox(height: 14),
                ],
                SizedBox(
                  width: double.infinity,
                  child: AnimatedPressButton(
                    onPressed:
                        auth.loading ? null : () => auth.signInWithGoogle(),
                    height: 60,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF121212),
                    foregroundColor: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.g_mobiledata,
                            color: Colors.white, size: 27),
                        const SizedBox(width: 12),
                        Text(
                          context.t('signInWithGoogle'),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
                if (auth.loading) ...[
                  const SizedBox(height: 18),
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: Colors.white),
                  ),
                ],
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
