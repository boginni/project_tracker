import 'package:flutter/material.dart';
import '../entities/feature_graph_layout.dart';

class FeatureGraphHeaderWidget extends StatelessWidget {
  const FeatureGraphHeaderWidget({
    super.key,
    required this.leftEdge,
    required this.width,
    required this.label,
  });

  final double leftEdge;
  final double width;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: leftEdge,
      top: 0,
      width: width,
      height: FeatureGraphLayout.headerHeight - 8,
      child: Text(label, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
