import 'tracked_project_entity.dart';

class AffectedProjectEntity {
  final TrackedProjectEntity project;
  final bool hasThisVersion;
  final bool isDirectChange;

  const AffectedProjectEntity({
    required this.project,
    required this.hasThisVersion,
    required this.isDirectChange,
  });
}
