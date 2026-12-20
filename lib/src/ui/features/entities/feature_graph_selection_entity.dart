import '../../../domain/dto/entities/feature_map_entity.dart';
import 'feature_graph_highlight_entity.dart';
import '../controllers/feature_graph_node_kind_enum.dart';

class FeatureGraphSelectionEntity {
  const FeatureGraphSelectionEntity({required this.kind, required this.id});

  final FeatureGraphNodeKindEnum kind;
  final String id;

  FeatureGraphHighlightEntity highlightIn(FeatureMapEntity map) {
    final features = switch (kind) {
      FeatureGraphNodeKindEnum.library => {
        for (final feature in map.features)
          if (feature.library == id) feature.key,
      },
      FeatureGraphNodeKindEnum.feature => {id},
      FeatureGraphNodeKindEnum.project => {
        for (final consumer in map.consumers)
          if (consumer.project.name == id) ...consumer.features,
      },
    };

    final projects = switch (kind) {
      FeatureGraphNodeKindEnum.project => {id},
      _ => {
        for (final feature in map.features)
          if (features.contains(feature.key)) ...feature.usedBy,
      },
    };

    return FeatureGraphHighlightEntity(
      libraries: {for (final feature in features) feature.split('/').first},
      features: features,
      projects: projects,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FeatureGraphSelectionEntity &&
      other.kind == kind &&
      other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}
