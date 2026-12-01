import 'package:flutter/material.dart';
import '../core/theme/colors.dart';

/// Soft, rounded surface used across the app.
/// White in light mode / deep green in dark mode, with a gentle shadow.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final double radius;
  final Color? color;
  final bool shadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.gradient,
    this.onTap,
    this.radius = 26,
    this.color,
    this.shadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radiusValue = BorderRadius.circular(radius);
    final background = color ?? (dark ? AppColors.card : AppColors.surface);
    final borderColor =
        dark ? AppColors.borderDark : AppColors.border.withValues(alpha: .9);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radiusValue,
        boxShadow: !shadow
            ? null
            : [
                BoxShadow(
                  color: gradient != null
                      ? (dark ? AppColors.darkPrimary : AppColors.primary)
                          .withValues(alpha: dark ? .22 : .22)
                      : Colors.black.withValues(alpha: dark ? .28 : .045),
                  blurRadius: gradient != null ? 30 : 22,
                  offset: Offset(0, gradient != null ? 16 : 10),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radiusValue,
          onTap: onTap,
          child: Ink(
            padding: padding,
            decoration: BoxDecoration(
              color: gradient == null ? background : null,
              gradient: gradient,
              borderRadius: radiusValue,
              border: Border.all(
                color: gradient == null
                    ? borderColor
                    : Colors.white.withValues(alpha: .18),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
