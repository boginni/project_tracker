import 'tracked_project_entity.dart';

class FeatureConsumerEntity {
  const FeatureConsumerEntity({required this.project, required this.features});

  final TrackedProjectEntity project;
  final List<String> features;
}
