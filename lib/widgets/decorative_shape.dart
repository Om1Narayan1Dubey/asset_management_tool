import 'package:flutter/material.dart';
import 'dart:math' as math;

class DecorativeShape extends StatelessWidget {
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double size;
  final double angle;
  final Color color;

  const DecorativeShape({
    super.key,
    this.top,
    this.bottom,
    this.left,
    this.right,
    this.size = 200,
    this.angle = 0,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,

      child: Transform.rotate(
        angle: angle * math.pi / 180,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(40),
          ),
        ),
      ),
    );
  }
}
