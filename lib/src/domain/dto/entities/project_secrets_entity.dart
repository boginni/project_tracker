import 'project_identity_entity.dart';
import 'secret_file_entity.dart';
import 'secret_file_status_enum.dart';

class ProjectSecretsEntity {
  const ProjectSecretsEntity({required this.project, this.files = const []});

  final ProjectIdentityEntity project;
  final List<SecretFileEntity> files;

  bool get hasChanges =>
      files.any((file) => file.status == SecretFileStatusEnum.changed);

  List<String> get changedPaths => files
      .where((file) => file.status == SecretFileStatusEnum.changed)
      .map((file) => file.path)
      .toList();
}
