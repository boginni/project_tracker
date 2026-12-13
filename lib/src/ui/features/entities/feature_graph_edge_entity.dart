import 'package:flutter/material.dart';

class FeatureGraphEdgeEntity {
  const FeatureGraphEdgeEntity({
    required this.from,
    required this.to,
    required this.isHighlighted,
  });

  final Offset from;
  final Offset to;
  final bool isHighlighted;
}
