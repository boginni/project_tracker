import 'dart:math' as math;
import 'dart:ui';

import '../../../domain/dto/entities/feature_consumer_entity.dart';
import '../../../domain/dto/entities/feature_map_entity.dart';
import 'feature_graph_edge_entity.dart';
import 'feature_graph_highlight_entity.dart';

const _rowHeight = 36.0;
const _rowGap = 8.0;
const _libraryGap = 24.0;

FeatureGraphLayout featureGraphLayoutOf(
  FeatureMapEntity map, {
  required double width,
}) {
  final graphWidth = math.max(width, FeatureGraphLayout.minWidth);
  final libraryRects = <String, Rect>{};
  final featureRects = <String, Rect>{};
  final projectRects = <String, Rect>{};
  final consumers = [
    ...map.consumers.where((consumer) => consumer.features.isNotEmpty),
    ...map.consumers.where((consumer) => consumer.features.isEmpty),
  ];
  var featureTop = FeatureGraphLayout.headerHeight;
  var projectTop = FeatureGraphLayout.headerHeight;

  for (final library in map.libraries) {
    final libraryTop = featureTop;

    for (final feature in library.features) {
      featureRects[feature.key] = Rect.fromLTWH(
        FeatureGraphLayout.featureLeft,
        featureTop,
        FeatureGraphLayout.featureWidth,
        _rowHeight,
      );
      featureTop += _rowHeight + _rowGap;
    }

    if (library.features.isEmpty) {
      featureTop += _rowHeight + _rowGap;
    }

    libraryRects[library.project.name] = Rect.fromLTRB(
      0,
      libraryTop,
      FeatureGraphLayout.libraryWidth,
      featureTop - _rowGap,
    );
    featureTop += _libraryGap;
  }

  for (var index = 0; index < consumers.length; index++) {
    final consumer = consumers[index];

    if (index > 0 &&
        consumer.features.isEmpty &&
        consumers[index - 1].features.isNotEmpty) {
      projectTop += _libraryGap;
    }

    projectRects[consumer.project.name] = Rect.fromLTWH(
      graphWidth - FeatureGraphLayout.projectWidth,
      projectTop,
      FeatureGraphLayout.projectWidth,
      _rowHeight,
    );
    projectTop += _rowHeight + _rowGap;
  }

  return FeatureGraphLayout(
    consumers: consumers,
    libraryRects: libraryRects,
    featureRects: featureRects,
    projectRects: projectRects,
    size: Size(graphWidth, math.max(featureTop, projectTop)),
  );
}

/// Where each library, feature and project of the map is drawn.
class FeatureGraphLayout {
  const FeatureGraphLayout({
    required this.consumers,
    required this.libraryRects,
    required this.featureRects,
    required this.projectRects,
    required this.size,
  });

  static const headerHeight = 32.0;
  static const libraryWidth = 180.0;
  static const featureWidth = 240.0;
  static const projectWidth = 220.0;
  static const featureLeft = libraryWidth + _columnGap;
  static const minWidth = featureLeft + featureWidth + 120 + projectWidth;
  static const _columnGap = 16.0;

  /// The ones that use no feature come last.
  final List<FeatureConsumerEntity> consumers;
  final Map<String, Rect> libraryRects;
  final Map<String, Rect> featureRects;
  final Map<String, Rect> projectRects;
  final Size size;

  double get projectLeft => size.width - projectWidth;

  List<FeatureGraphEdgeEntity> edges(FeatureGraphHighlightEntity? highlight) =>
      [
        for (final consumer in consumers)
          for (final featureKey in consumer.features)
            if (featureRects[featureKey] case final featureRect?)
              FeatureGraphEdgeEntity(
                from: featureRect.centerRight,
                to: projectRects[consumer.project.name]!.centerLeft,
                isHighlighted:
                    highlight != null &&
                    highlight.features.contains(featureKey) &&
                    highlight.projects.contains(consumer.project.name),
              ),
      ];
}
