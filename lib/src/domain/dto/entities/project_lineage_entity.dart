import 'harness_setup_entity.dart';
import 'project_group_entity.dart';

class ProjectLineageEntity {
  final HarnessSetupEntity? setup;
  final ProjectGroupEntity? group;
  final bool isOutdated;

  const ProjectLineageEntity({
    this.setup,
    this.group,
    this.isOutdated = false,
  });

  static const none = ProjectLineageEntity();
}
