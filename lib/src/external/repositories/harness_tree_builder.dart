import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/harness_tree_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/project_lineage_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/tracker_datasource.dart';

class HarnessTreeBuilder {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final HarnessHistoryDatasource historyDatasource;

  const HarnessTreeBuilder(
    this.trackerDatasource,
    this.harnessDatasource,
    this.historyDatasource,
  );

  static String setupLayer(String id) => 'setups/$id';

  static String groupLayer(String id) => 'groups/$id';

  static String projectLayer(String name) => 'projects/$name';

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
            setupLayer(setup.id),
            if (group != null) groupLayer(group.id),
          ]);

    return ProjectLineageEntity(
      setup: setup,
      group: group,
      versionsBehind: behind ?? 0,
      neverSynced: behind == null,
    );
  }
}
