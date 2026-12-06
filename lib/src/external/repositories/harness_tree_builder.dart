import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/harness_tree_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/project_lineage_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/tracker_datasource.dart';

class HarnessTreeBuilder {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;

  const HarnessTreeBuilder(this.trackerDatasource, this.harnessDatasource);

  Future<HarnessTreeEntity> build([
    List<TrackedProjectEntity>? knownProjects,
  ]) async {
    final setups = await trackerDatasource.getSetups();
    final groups = await trackerDatasource.getGroups();
    final projects = knownProjects ?? await trackerDatasource.getProjects();
    final placed = <String>{};

    List<TrackedProjectEntity> take(bool Function(TrackedProjectEntity) test) {
      final found = projects.where(test).toList();
      placed.addAll(found.map((project) => project.name));

      return found;
    }

    final nodes = [
      for (final setup in setups)
        SetupNodeEntity(
          setup: setup,
          claudeMdModifiedAt: harnessDatasource.modifiedAt(setup.claudeMdPath),
          groups: [
            for (final group in groups.where((g) => g.setupId == setup.id))
              GroupNodeEntity(
                group: group,
                claudeMdModifiedAt: harnessDatasource.modifiedAt(
                  group.claudeMdPath,
                ),
                projects: take((project) => project.groupId == group.id),
              ),
          ],
          projects: take(
            (project) => project.groupId == null && project.setupId == setup.id,
          ),
        ),
    ];

    return HarnessTreeEntity(
      setups: nodes,
      unassignedProjects: [
        for (final project in projects)
          if (!placed.contains(project.name)) project,
      ],
    );
  }

  ProjectLineageEntity lineageOf(
    TrackedProjectEntity project,
    HarnessTreeEntity tree,
  ) {
    final groupNode = tree.groupNodeById(project.groupId);
    final ProjectGroupEntity? group = groupNode?.group;
    final HarnessSetupEntity? setup = tree.setupById(
      group?.setupId ?? project.setupId,
    );

    if (setup == null) {
      return ProjectLineageEntity.none;
    }

    final setupNode = tree.setups.firstWhere((node) => node.setup == setup);
    final layerTimes = [
      setupNode.claudeMdModifiedAt,
      groupNode?.claudeMdModifiedAt,
    ].nonNulls;

    final syncedAt = project.harnessSyncedAt;
    final isOutdated =
        syncedAt == null || layerTimes.any((time) => time.isAfter(syncedAt));

    return ProjectLineageEntity(
      setup: setup,
      group: group,
      isOutdated: isOutdated,
    );
  }
}
