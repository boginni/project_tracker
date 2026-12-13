class FeatureGraphHighlightEntity {
  const FeatureGraphHighlightEntity({
    required this.libraries,
    required this.features,
    required this.projects,
  });

  final Set<String> libraries;
  final Set<String> features;
  final Set<String> projects;
}
