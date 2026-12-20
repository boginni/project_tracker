import 'dart:isolate';

import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/harness_tree_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/project_lineage_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../formats/harness_layer_format.dart';
import 'harness_datasource.dart';
import 'harness_history_datasource.dart';
import 'tracker_datasource.dart';

class HarnessTreeDatasource {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final HarnessHistoryDatasource historyDatasource;

  const HarnessTreeDatasource(
    this.trackerDatasource,
    this.harnessDatasource,
    this.historyDatasource,
  );

  Future<HarnessTreeEntity> readTree() => Isolate.run(getTree);

  Future<HarnessTreeEntity> getTree([
    List<TrackedProjectEntity>? knownProjects,
  ]) async {
    final setups = await trackerDatasource.getSetups();
    final groups = await trackerDatasource.getGroups();
    final projects = knownProjects ?? await trackerDatasource.getProjects();
    final nodes = [
      for (final setup in setups)
        SetupNodeEntity(
          setup: setup,
          claudeMdModifiedAt: await harnessDatasource.modifiedAt(
            setup.claudeMdPath,
          ),
          groups: [
            for (final group in groups)
              if (group.setupId == setup.id) await _groupNode(group, projects),
          ],
          projects: [
            for (final project in projects)
              if (project.groupId == null && project.setupId == setup.id)
                project,
          ],
        ),
    ];
    final placedNames = {
      for (final node in nodes) ...[
        for (final group in node.groups)
          for (final project in group.projects) project.name,

        for (final project in node.projects) project.name,
      ],
    };

    return HarnessTreeEntity(
      setups: nodes,
      unassignedProjects: [
        for (final project in projects)
          if (placedNames.contains(project.name) == false) project,
      ],
    );
  }

  Future<GroupNodeEntity> _groupNode(
    ProjectGroupEntity group,
    List<TrackedProjectEntity> projects,
  ) async => GroupNodeEntity(
    group: group,
    claudeMdModifiedAt: await harnessDatasource.modifiedAt(group.claudeMdPath),
    projects: [
      for (final project in projects)
        if (project.groupId == group.id) project,
    ],
  );

  Future<ProjectLineageEntity> lineageOf(
    TrackedProjectEntity project,
    HarnessTreeEntity tree,
  ) async {
    final groupNode = tree.groupNodeById(project.groupId);
    final ProjectGroupEntity? group = groupNode?.group;
    final HarnessSetupEntity? setup = tree.setupById(
      group?.setupId ?? project.setupId,
    );

    if (setup == null) {
      return ProjectLineageEntity.none;
    }

    final version = project.harnessVersion;
    final behind = version == null
        ? null
        : await historyDatasource.versionsSince(version, [
            const HarnessLayerFormat().setupLayer(setup.id),
            if (group != null) const HarnessLayerFormat().groupLayer(group.id),
          ]);

    return ProjectLineageEntity(
      setup: setup,
      group: group,
      versionsBehind: behind ?? 0,
      neverSynced: behind == null,
    );
  }
}
