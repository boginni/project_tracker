import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/affected_project_entity.dart';
import '../../domain/dto/entities/harness_history_entity.dart';
import '../../domain/dto/entities/harness_version_detail_entity.dart';
import '../../domain/dto/entities/harness_version_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/harness_history_repository.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/tracker_datasource.dart';
import 'harness_tree_builder.dart';

class HarnessHistoryRepositoryImpl implements HarnessHistoryRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final HarnessHistoryDatasource historyDatasource;

  const HarnessHistoryRepositoryImpl(
    this.trackerDatasource,
    this.harnessDatasource,
    this.historyDatasource,
  );

  static const initialMessage = 'Initial harness snapshot';

  @override
  Future<Result<HarnessHistoryEntity>> getHistory() async {
    try {
      await _snapshot();

      return Result.success(
        HarnessHistoryEntity(
          pendingChanges: await historyDatasource.pendingChanges(),
          versions: await historyDatasource.log(),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<HarnessVersionDetailEntity>> getVersion(String hash) async {
    try {
      final version = await historyDatasource.version(hash);

      if (version == null) {
        return Result.failure(VersionNotFoundFailure(hash, StackTrace.current));
      }

      return Result.success(
        HarnessVersionDetailEntity(
          version: version,
          diffs: await historyDatasource.versionDiff(version.hash),
          affectedProjects: await _affectedProjects(version),
          historyDirectory: historyDatasource.historyDirectory,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<HarnessVersionEntity?>> commit(String message) async {
    try {
      await _snapshot();

      final hash = await historyDatasource.commit(message.trim());

      return Result.success(
        hash == null ? null : await historyDatasource.version(hash),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<void> _snapshot() async {
    await historyDatasource.ensureRepository();

    final setups = await trackerDatasource.getSetups();
    final groups = await trackerDatasource.getGroups();
    final projects = await trackerDatasource.getProjects();

    Map<String, String> layer(String prefix, Map<String, String> files) => {
      for (final MapEntry(key: relative, value: source) in files.entries)
        '$prefix/$relative': source,
    };

    await historyDatasource.mirror({
      for (final setup in setups)
        ...layer(
          HarnessTreeBuilder.setupLayer(setup.id),
          harnessDatasource.harnessFilesByRelativePath(setup.templateDirectory),
        ),
      for (final group in groups)
        '${HarnessTreeBuilder.groupLayer(group.id)}/CLAUDE.md':
            group.claudeMdPath,
      for (final project in projects)
        ...layer(
          HarnessTreeBuilder.projectLayer(project.name),
          harnessDatasource.harnessFilesByRelativePath(project.path),
        ),
    });

    if (await historyDatasource.head() == null) {
      await historyDatasource.commit(initialMessage);
    }
  }

  Future<List<AffectedProjectEntity>> _affectedProjects(
    HarnessVersionEntity version,
  ) async {
    final layers = version.layers;
    final groups = await trackerDatasource.getGroups();
    final projects = await trackerDatasource.getProjects();
    final affected = <AffectedProjectEntity>[];

    for (final project in projects) {
      final isDirect = layers.contains(
        HarnessTreeBuilder.projectLayer(project.name),
      );
      final inheritsChange = _layersOf(project, groups).any(layers.contains);

      if (!isDirect && !inheritsChange) {
        continue;
      }

      final projectVersion = project.harnessVersion;

      affected.add(
        AffectedProjectEntity(
          project: project,
          isDirectChange: isDirect && !inheritsChange,
          hasThisVersion:
              projectVersion != null &&
              await historyDatasource.isAncestor(version.hash, projectVersion),
        ),
      );
    }

    return affected;
  }

  List<String> _layersOf(
    TrackedProjectEntity project,
    List<ProjectGroupEntity> groups,
  ) {
    final group = groups.where((g) => g.id == project.groupId).firstOrNull;
    final setupId = group?.setupId ?? project.setupId;

    return [
      if (setupId != null) HarnessTreeBuilder.setupLayer(setupId),
      if (group != null) HarnessTreeBuilder.groupLayer(group.id),
    ];
  }
}
