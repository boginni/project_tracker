import 'dart:math' as math;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/feature_consumer_entity.dart';
import '../../../domain/dto/entities/feature_map_entity.dart';
import '../controllers/feature_graph_node_kind_enum.dart';
import '../controllers/feature_graph_selection.dart';
import 'feature_graph_edge_painter.dart';
import 'feature_graph_node.dart';

class FeaturesSuccessComponent extends StatelessWidget {
  const FeaturesSuccessComponent({
    super.key,
    required this.map,
    required this.selection,
    required this.onSelect,
    required this.onClearSelection,
  });

  static const _rowHeight = 36.0;
  static const _rowGap = 8.0;
  static const _libraryGap = 24.0;
  static const _libraryWidth = 180.0;
  static const _featureWidth = 240.0;
  static const _projectWidth = 220.0;
  static const _columnGap = 16.0;
  static const _headerHeight = 32.0;

  final FeatureMapEntity map;
  final FeatureGraphSelection? selection;
  final void Function(FeatureGraphNodeKindEnum kind, String id) onSelect;
  final VoidCallback onClearSelection;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highlight = selection?.highlightIn(map);
    final consumers = [
      ...map.consumers.where((consumer) => consumer.features.isNotEmpty),
      ...map.consumers.where((consumer) => consumer.features.isEmpty),
    ];

    final featureTops = <String, double>{};
    final libraryBlocks = <String, (double, double)>{};
    var y = _headerHeight;
    for (final library in map.libraries) {
      final start = y;
      for (final feature in library.features) {
        featureTops[feature.key] = y;
        y += _rowHeight + _rowGap;
      }
      if (library.features.isEmpty) {
        y += _rowHeight + _rowGap;
      }
      libraryBlocks[library.project.name] = (start, y - _rowGap);
      y += _libraryGap;
    }
    final featuresBottom = y;

    final projectTops = <String, double>{};
    y = _headerHeight;
    for (final (index, consumer) in consumers.indexed) {
      if (index > 0 &&
          consumer.features.isEmpty &&
          consumers[index - 1].features.isNotEmpty) {
        y += _libraryGap;
      }
      projectTops[consumer.project.name] = y;
      y += _rowHeight + _rowGap;
    }
    final height = math.max(featuresBottom, y);

    bool dimmed(Set<String>? highlighted, String id) =>
        highlighted != null && !highlighted.contains(id);

    return GestureDetector(
      onTap: onClearSelection,
      behavior: HitTestBehavior.translucent,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = math.max(
              constraints.maxWidth,
              _libraryWidth + _columnGap + _featureWidth + 120 + _projectWidth,
            );
            const featureLeft = _libraryWidth + _columnGap;
            final projectLeft = width - _projectWidth;

            final edges = [
              for (final consumer in consumers)
                for (final key in consumer.features)
                  if (featureTops[key] case final top?)
                    FeatureGraphEdge(
                      from: Offset(
                        featureLeft + _featureWidth,
                        top + _rowHeight / 2,
                      ),
                      to: Offset(
                        projectLeft,
                        projectTops[consumer.project.name]! + _rowHeight / 2,
                      ),
                      isHighlighted:
                          highlight != null &&
                          highlight.features.contains(key) &&
                          highlight.projects.contains(consumer.project.name),
                    ),
            ];

            return SizedBox(
              width: width,
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: FeatureGraphEdgePainter(
                        edges: edges,
                        color: colors.outline,
                        highlightColor: colors.primary,
                        isFocused: highlight != null,
                      ),
                    ),
                  ),
                  _header(context, 0, _libraryWidth, context.l10n.libraries),
                  _header(
                    context,
                    featureLeft,
                    _featureWidth,
                    context.l10n.features,
                  ),
                  _header(
                    context,
                    projectLeft,
                    _projectWidth,
                    context.l10n.projects,
                  ),
                  for (final library in map.libraries)
                    Positioned(
                      left: 0,
                      top: libraryBlocks[library.project.name]!.$1,
                      width: _libraryWidth,
                      height:
                          libraryBlocks[library.project.name]!.$2 -
                          libraryBlocks[library.project.name]!.$1,
                      child: FeatureGraphNode(
                        title: library.project.name,
                        subtitle: '${library.features.length}',
                        tooltip: library.project.path,
                        isEmphasized: true,
                        isSelected:
                            selection ==
                            FeatureGraphSelection(
                              kind: FeatureGraphNodeKindEnum.library,
                              id: library.project.name,
                            ),
                        isDimmed: dimmed(
                          highlight?.libraries,
                          library.project.name,
                        ),
                        onTap: () => onSelect(
                          FeatureGraphNodeKindEnum.library,
                          library.project.name,
                        ),
                      ),
                    ),
                  for (final feature in map.features)
                    Positioned(
                      left: featureLeft,
                      top: featureTops[feature.key],
                      width: _featureWidth,
                      height: _rowHeight,
                      child: FeatureGraphNode(
                        title: feature.name,
                        subtitle: feature.version,
                        tooltip: feature.description,
                        isEmphasized: feature.usedBy.isNotEmpty,
                        isSelected:
                            selection ==
                            FeatureGraphSelection(
                              kind: FeatureGraphNodeKindEnum.feature,
                              id: feature.key,
                            ),
                        isDimmed: dimmed(highlight?.features, feature.key),
                        onTap: () => onSelect(
                          FeatureGraphNodeKindEnum.feature,
                          feature.key,
                        ),
                      ),
                    ),
                  for (final consumer in consumers)
                    Positioned(
                      left: projectLeft,
                      top: projectTops[consumer.project.name],
                      width: _projectWidth,
                      height: _rowHeight,
                      child: _projectNode(context, consumer, highlight),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header(
    BuildContext context,
    double left,
    double width,
    String label,
  ) {
    return Positioned(
      left: left,
      top: 0,
      width: width,
      height: _headerHeight - 8,
      child: Text(label, style: Theme.of(context).textTheme.titleSmall),
    );
  }

  Widget _projectNode(
    BuildContext context,
    FeatureConsumerEntity consumer,
    FeatureGraphHighlight? highlight,
  ) {
    final name = consumer.project.name;

    return FeatureGraphNode(
      title: name,
      subtitle: consumer.features.isEmpty
          ? context.l10n.no_features
          : '${consumer.features.length}',
      tooltip: consumer.project.path,
      isEmphasized: consumer.features.isNotEmpty,
      isSelected:
          selection ==
          FeatureGraphSelection(
            kind: FeatureGraphNodeKindEnum.project,
            id: name,
          ),
      isDimmed:
          (highlight != null && !highlight.projects.contains(name)) ||
          (highlight == null && consumer.features.isEmpty),
      onTap: () => onSelect(FeatureGraphNodeKindEnum.project, name),
    );
  }
}
