import '../../../../domain/dto/entities/tracked_project_entity.dart';
import '../pubspec_model.dart';

class FeatureMapProjectRecord {
  const FeatureMapProjectRecord({
    required this.project,
    required this.hasApp,
    required this.packages,
    required this.pathDependencies,
  });

  final TrackedProjectEntity project;
  final bool hasApp;
  final List<PubspecModel> packages;
  final List<String> pathDependencies;
}
