import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/entities/feature_map_entity.dart';
import '../controllers/feature_graph_node_kind_enum.dart';
import '../entities/feature_graph_selection_entity.dart';
import 'feature_graph_node_widget.dart';
import '../entities/feature_graph_layout.dart';
import '../entities/feature_graph_highlight_entity.dart';
import 'feature_graph_header_widget.dart';

class FeatureGraphNodesComponent extends StatelessWidget {
  const FeatureGraphNodesComponent({
    super.key,
    required this.map,
    required this.layout,
    required this.selection,
    required this.highlight,
    required this.onSelect,
  });

  final FeatureMapEntity map;
  final FeatureGraphLayout layout;
  final FeatureGraphSelectionEntity? selection;
  final FeatureGraphHighlightEntity? highlight;
  final void Function(FeatureGraphNodeKindEnum kind, String id) onSelect;

  @override
  Widget build(BuildContext context) {
    final highlight = this.highlight;

    return Stack(
      children: [
        FeatureGraphHeaderWidget(
          leftEdge: 0,
          width: FeatureGraphLayout.libraryWidth,
          label: context.l10n.libraries,
        ),
        FeatureGraphHeaderWidget(
          leftEdge: FeatureGraphLayout.featureLeft,
          width: FeatureGraphLayout.featureWidth,
          label: context.l10n.features,
        ),
        FeatureGraphHeaderWidget(
          leftEdge: layout.projectLeft,
          width: FeatureGraphLayout.projectWidth,
          label: context.l10n.projects,
        ),

        for (final library in map.libraries)
          Positioned.fromRect(
            rect: layout.libraryRects[library.project.name]!,
            child: FeatureGraphNodeWidget(
              title: library.project.name,
              subtitle: '${library.features.length}',
              tooltip: library.project.path,
              isEmphasized: true,
              isSelected:
                  selection ==
                  FeatureGraphSelectionEntity(
                    kind: FeatureGraphNodeKindEnum.library,
                    id: library.project.name,
                  ),
              isDimmed:
                  highlight != null &&
                  !highlight.libraries.contains(library.project.name),
              onTap: () => onSelect(
                FeatureGraphNodeKindEnum.library,
                library.project.name,
              ),
            ),
          ),

        for (final feature in map.features)
          Positioned.fromRect(
            rect: layout.featureRects[feature.key]!,
            child: FeatureGraphNodeWidget(
              title: feature.name,
              subtitle: feature.version,
              tooltip: feature.description,
              isEmphasized: feature.usedBy.isNotEmpty,
              isSelected:
                  selection ==
                  FeatureGraphSelectionEntity(
                    kind: FeatureGraphNodeKindEnum.feature,
                    id: feature.key,
                  ),
              isDimmed:
                  highlight != null &&
                  !highlight.features.contains(feature.key),
              onTap: () =>
                  onSelect(FeatureGraphNodeKindEnum.feature, feature.key),
            ),
          ),

        for (final consumer in layout.consumers)
          Positioned.fromRect(
            rect: layout.projectRects[consumer.project.name]!,
            child: FeatureGraphNodeWidget(
              title: consumer.project.name,
              subtitle: consumer.features.isEmpty
                  ? context.l10n.no_features
                  : '${consumer.features.length}',
              tooltip: consumer.project.path,
              isEmphasized: consumer.features.isNotEmpty,
              isSelected:
                  selection ==
                  FeatureGraphSelectionEntity(
                    kind: FeatureGraphNodeKindEnum.project,
                    id: consumer.project.name,
                  ),
              isDimmed: highlight == null
                  ? consumer.features.isEmpty
                  : !highlight.projects.contains(consumer.project.name),
              onTap: () => onSelect(
                FeatureGraphNodeKindEnum.project,
                consumer.project.name,
              ),
            ),
          ),
      ],
    );
  }
}
