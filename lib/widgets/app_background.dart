import 'package:flutter/material.dart';

import '../core/theme/colors.dart';

/// Soft gradient backdrop with mint / coral glows.
/// Wrap a screen body with it to get the airy fitness look.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? [const Color(0xFF101A33), AppColors.ink]
                    : [AppColors.bgTop, AppColors.bg],
              ),
            ),
          ),
        ),
        Positioned(
          top: -110,
          right: -80,
          child: _Glow(
            color: (dark ? AppColors.darkPrimary : AppColors.mint)
                .withValues(alpha: dark ? .30 : .34),
            size: 280,
          ),
        ),
        Positioned(
          top: 150,
          left: -110,
          child: _Glow(
            color: (dark ? AppColors.darkCyan : AppColors.accent)
                .withValues(alpha: dark ? .14 : .13),
            size: 240,
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      );
}
