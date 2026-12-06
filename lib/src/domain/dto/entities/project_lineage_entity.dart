import 'harness_setup_entity.dart';
import 'project_group_entity.dart';

class ProjectLineageEntity {
  final HarnessSetupEntity? setup;
  final ProjectGroupEntity? group;
  final int versionsBehind;
  final bool neverSynced;

  const ProjectLineageEntity({
    this.setup,
    this.group,
    this.versionsBehind = 0,
    this.neverSynced = false,
  });

  bool get isOutdated => setup != null && (neverSynced || versionsBehind > 0);

  static const none = ProjectLineageEntity();
}
