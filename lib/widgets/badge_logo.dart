import 'package:flutter/material.dart';

class BadgeLogo extends StatelessWidget {
  final double size;
  const BadgeLogo({super.key, this.size = 96});
  @override
  Widget build(BuildContext context) => ClipOval(
        child: Image.asset('assets/logo/badge.png', width: size, height: size),
      );
}
