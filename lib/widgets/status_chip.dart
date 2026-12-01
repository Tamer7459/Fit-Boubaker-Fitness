import 'package:flutter/material.dart';
import '../core/theme/colors.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip(this.label, this.color, {super.key});

  /// Colour by days remaining.
  static Color forDays(int d) => d < 0
      ? AppColors.danger
      : (d <= 7 ? AppColors.warning : AppColors.success);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .15),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: color.withValues(alpha: .18)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 11.5, fontWeight: FontWeight.w700)),
      );
}
