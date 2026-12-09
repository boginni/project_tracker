import '../../../domain/dto/entities/feature_map_entity.dart';
import 'feature_graph_node_kind_enum.dart';

class FeatureGraphSelection {
  const FeatureGraphSelection({required this.kind, required this.id});

  final FeatureGraphNodeKindEnum kind;
  final String id;

  FeatureGraphHighlight highlightIn(FeatureMapEntity map) {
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

    return FeatureGraphHighlight(
      libraries: {for (final key in features) key.split('/').first},
      features: features,
      projects: projects,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FeatureGraphSelection && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}

class FeatureGraphHighlight {
  const FeatureGraphHighlight({
    required this.libraries,
    required this.features,
    required this.projects,
  });

  final Set<String> libraries;
  final Set<String> features;
  final Set<String> projects;
}
