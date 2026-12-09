import 'library_feature_entity.dart';
import 'tracked_project_entity.dart';

class FeatureLibraryEntity {
  const FeatureLibraryEntity({required this.project, required this.features});

  final TrackedProjectEntity project;
  final List<LibraryFeatureEntity> features;
}
