import 'project_group_entity.dart';
import 'project_identity_entity.dart';

class ProjectGroupDetailEntity {
  const ProjectGroupDetailEntity({required this.group, required this.members});

  final ProjectGroupEntity group;
  final List<ProjectIdentityEntity> members;
}
