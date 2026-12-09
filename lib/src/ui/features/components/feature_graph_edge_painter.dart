import 'package:flutter/material.dart';

class FeatureGraphEdge {
  const FeatureGraphEdge({
    required this.from,
    required this.to,
    required this.isHighlighted,
  });

  final Offset from;
  final Offset to;
  final bool isHighlighted;
}

class FeatureGraphEdgePainter extends CustomPainter {
  const FeatureGraphEdgePainter({
    required this.edges,
    required this.color,
    required this.highlightColor,
    required this.isFocused,
  });

  final List<FeatureGraphEdge> edges;
  final Color color;
  final Color highlightColor;
  final bool isFocused;

  @override
  void paint(Canvas canvas, Size size) {
    final ordered = [
      ...edges.where((edge) => !edge.isHighlighted),
      ...edges.where((edge) => edge.isHighlighted),
    ];

    for (final edge in ordered) {
      final middle = (edge.from.dx + edge.to.dx) / 2;
      final path = Path()
        ..moveTo(edge.from.dx, edge.from.dy)
        ..cubicTo(
          middle,
          edge.from.dy,
          middle,
          edge.to.dy,
          edge.to.dx,
          edge.to.dy,
        );
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = edge.isHighlighted ? 2 : 1.2
        ..color = edge.isHighlighted
            ? highlightColor
            : color.withValues(alpha: isFocused ? 0.15 : 0.6);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(FeatureGraphEdgePainter oldDelegate) =>
      oldDelegate.edges != edges ||
      oldDelegate.color != color ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.isFocused != isFocused;
}
