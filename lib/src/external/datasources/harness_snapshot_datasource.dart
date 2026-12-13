import '../../domain/dto/entities/affected_project_entity.dart';
import '../../domain/dto/entities/harness_history_entity.dart';
import '../../domain/dto/entities/harness_version_detail_entity.dart';
import '../../domain/dto/entities/harness_version_entity.dart';
import '../formats/harness_layer_format.dart';
import 'isolate_datasource.dart';
import 'harness_datasource.dart';
import 'harness_history_datasource.dart';
import 'tracker_datasource.dart';

/// The harness history, once every project's files are copied to it.
class HarnessSnapshotDatasource {
  const HarnessSnapshotDatasource(
    this.trackerDatasource,
    this.harnessDatasource,
    this.historyDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final HarnessHistoryDatasource historyDatasource;
  final IsolateDatasource isolateDatasource;

  Future<HarnessHistoryEntity> getHistory() =>
      isolateDatasource.run(_readHistory);

  Future<HarnessVersionDetailEntity?> getVersion(String hash) =>
      isolateDatasource.run(() => _readVersion(hash));

  Future<HarnessHistoryEntity> _readHistory() async {
    await takeSnapshot();

    return HarnessHistoryEntity(
      pendingChanges: await historyDatasource.pendingChanges(),
      versions: await historyDatasource.log(),
    );
  }

  Future<HarnessVersionDetailEntity?> _readVersion(String hash) async {
    final version = await historyDatasource.version(hash);

    if (version == null) {
      return null;
    }

    return HarnessVersionDetailEntity(
      version: version,
      diffs: await historyDatasource.versionDiff(version.hash),
      affectedProjects: await _affectedProjects(version),
      historyDirectory: historyDatasource.historyDirectory,
    );
  }

  Future<void> takeSnapshot() async {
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
          const HarnessLayerFormat().setupLayer(setup.id),
          await harnessDatasource.harnessFilesByRelativePath(
            setup.templateDirectory,
          ),
        ),
      for (final group in groups)
        '${const HarnessLayerFormat().groupLayer(group.id)}/CLAUDE.md':
            group.claudeMdPath,
      for (final project in projects)
        ...layer(
          const HarnessLayerFormat().projectLayer(project.name),
          await harnessDatasource.harnessFilesByRelativePath(project.path),
        ),
    });

    if (await historyDatasource.head() == null) {
      await historyDatasource.commit('Initial harness snapshot');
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
        const HarnessLayerFormat().projectLayer(project.name),
      );
      final inheritsChange = const HarnessLayerFormat()
          .layersAbove(project, groups)
          .any(layers.contains);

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
}
