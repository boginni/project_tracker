import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';

/// Where each layer's files are kept in the harness history.
class HarnessLayerFormat {
  const HarnessLayerFormat();

  String setupLayer(String id) => 'setups/$id';

  String groupLayer(String id) => 'groups/$id';

  String projectLayer(String name) => 'projects/$name';

  List<String> layersAbove(
    TrackedProjectEntity project,
    List<ProjectGroupEntity> groups,
  ) {
    final group = groups
        .where((group) => group.id == project.groupId)
        .firstOrNull;
    final setupId = group?.setupId ?? project.setupId;

    return [
      if (setupId != null) setupLayer(setupId),
      if (group != null) groupLayer(group.id),
    ];
  }
}
