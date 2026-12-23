import '../../../../domain/dto/entities/tracked_project_entity.dart';

class LocalProjectRemoteRecord {
  const LocalProjectRemoteRecord({required this.project, this.remoteUrl});

  final TrackedProjectEntity project;
  final String? remoteUrl;
}
