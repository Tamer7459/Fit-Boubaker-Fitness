import 'package:flutter/material.dart';

/// Round initials avatar with a soft gradient, used across the app.
class MemberAvatar extends StatelessWidget {
  final String name;
  final double size;

  const MemberAvatar({super.key, required this.name, this.size = 46});

  static const _gradients = <List<Color>>[
    [Color(0xFF11B592), Color(0xFF34D3AE)],
    [Color(0xFFFF7A5C), Color(0xFFFFA36C)],
    [Color(0xFF3B82F6), Color(0xFF60A5FA)],
    [Color(0xFFF59E0B), Color(0xFFFBBF24)],
    [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
  ];

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  List<Color> get _colors {
    var sum = 0;
    for (final unit in name.codeUnits) {
      sum += unit;
    }
    return _gradients[sum % _gradients.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _colors,
        ),
        boxShadow: [
          BoxShadow(
            color: _colors.first.withValues(alpha: .28),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Center(
        child: Text(
          _initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * .34,
            letterSpacing: .5,
          ),
        ),
      ),
    );
  }
}

/// Small rounded icon tile used in stat cards and headers.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(size * .32),
        ),
        child: Icon(icon, color: color, size: size * .5),
      );
}
