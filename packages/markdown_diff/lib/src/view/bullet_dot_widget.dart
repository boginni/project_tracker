import 'package:flutter/material.dart';

class BulletDotWidget extends StatelessWidget {
  const BulletDotWidget({super.key, required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? color : null,
          border: Border.all(color: color, width: 1.2),
        ),
      ),
    );
  }
}
