import 'harness_setup_entity.dart';
import 'project_group_entity.dart';
import 'tracked_project_entity.dart';

class HarnessTreeEntity {
  final List<SetupNodeEntity> setups;
  final List<TrackedProjectEntity> unassignedProjects;

  const HarnessTreeEntity({
    required this.setups,
    required this.unassignedProjects,
  });

  List<ProjectGroupEntity> get groups => [
    for (final setup in setups)
      for (final group in setup.groups) group.group,
  ];

  HarnessSetupEntity? setupById(String? id) {
    for (final node in setups) {
      if (node.setup.id == id) {
        return node.setup;
      }
    }

    return null;
  }

  GroupNodeEntity? groupNodeById(String? id) {
    for (final setup in setups) {
      for (final group in setup.groups) {
        if (group.group.id == id) {
          return group;
        }
      }
    }

    return null;
  }
}

class SetupNodeEntity {
  final HarnessSetupEntity setup;
  final DateTime? claudeMdModifiedAt;
  final List<GroupNodeEntity> groups;
  final List<TrackedProjectEntity> projects;

  const SetupNodeEntity({
    required this.setup,
    required this.groups,
    required this.projects,
    this.claudeMdModifiedAt,
  });
}

class GroupNodeEntity {
  final ProjectGroupEntity group;
  final DateTime? claudeMdModifiedAt;
  final List<TrackedProjectEntity> projects;

  const GroupNodeEntity({
    required this.group,
    required this.projects,
    this.claudeMdModifiedAt,
  });
}
