import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/colors.dart';

class RingProgress extends StatelessWidget {
  final double value; // 0..1
  final double size, stroke;
  final Widget? child;
  final List<Color>? colors;
  const RingProgress({
    super.key,
    required this.value,
    this.size = 90,
    this.stroke = 9,
    this.child,
    this.colors,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(alignment: Alignment.center, children: [
          CustomPaint(
            size: Size.square(size),
            painter: _Ring(value.clamp(0, 1).toDouble(), stroke,
                colors ?? [Brand.primary(context), Brand.mint(context)]),
          ),
          if (child != null) child!,
        ]),
      );
}

class _Ring extends CustomPainter {
  final double v, w;
  final List<Color> colors;
  _Ring(this.v, this.w, this.colors);
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(w / 2, w / 2, s.width - w, s.height - w);
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = Colors.white.withValues(alpha: .10);
    c.drawArc(r, 0, math.pi * 2, false, bg);
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: colors,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(r);
    c.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, fg);
  }

  @override
  bool shouldRepaint(_Ring o) => o.v != v || o.w != w;
}
