import 'package:flutter/material.dart';

import '../../../domain/dto/entities/feature_map_entity.dart';
import '../controllers/feature_graph_node_kind_enum.dart';
import '../entities/feature_graph_layout.dart';
import '../entities/feature_graph_selection_entity.dart';
import 'feature_graph_edge_painter.dart';
import 'feature_graph_nodes_component.dart';

class FeaturesSuccessComponent extends StatelessWidget {
  const FeaturesSuccessComponent({
    super.key,
    required this.map,
    required this.selection,
    required this.onSelect,
    required this.onClearSelection,
  });

  final FeatureMapEntity map;
  final FeatureGraphSelectionEntity? selection;
  final void Function(FeatureGraphNodeKindEnum kind, String id) onSelect;
  final VoidCallback onClearSelection;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highlight = selection?.highlightIn(map);

    return GestureDetector(
      onTap: onClearSelection,
      behavior: HitTestBehavior.translucent,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = featureGraphLayoutOf(
              map,
              width: constraints.maxWidth,
            );

            return SizedBox.fromSize(
              size: layout.size,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: FeatureGraphEdgePainter(
                        edges: layout.edges(highlight),
                        color: colors.outline,
                        highlightColor: colors.primary,
                        isFocused: highlight != null,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: FeatureGraphNodesComponent(
                      map: map,
                      layout: layout,
                      selection: selection,
                      highlight: highlight,
                      onSelect: onSelect,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
