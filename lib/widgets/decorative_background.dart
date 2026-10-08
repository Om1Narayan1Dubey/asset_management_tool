import 'package:flutter/material.dart';
import 'decorative_shape.dart';

class DecorativeBackground extends StatelessWidget {
  final Widget child;

  const DecorativeBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF60A5FA)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          const DecorativeShape(top: 30, right: -60, size: 180, angle: 20),
          const DecorativeShape(bottom: 140, left: -70, size: 220, angle: -15),
          const DecorativeShape(bottom: -60, right: -40, size: 200, angle: 35),

          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
