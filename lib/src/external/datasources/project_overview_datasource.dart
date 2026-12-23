import 'dart:typed_data';

import 'package:feature_git/feature_git.dart';
import '../../domain/dto/entities/base_comparison_entity.dart';
import '../../domain/dto/entities/harness_preview_entity.dart';
import '../../domain/dto/entities/project_detail_entity.dart';
import '../../domain/dto/entities/project_lineage_entity.dart';
import '../../domain/dto/entities/project_identity_entity.dart';
import '../../domain/dto/entities/project_overview_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import 'isolate_datasource.dart';
import 'flutter_datasource.dart';
import 'harness_datasource.dart';
import 'harness_preview_datasource.dart';
import 'git_remote_datasource.dart';
import 'project_icon_datasource.dart';
import 'pubspec_datasource.dart';
import 'tracker_datasource.dart';
import 'harness_comparison_datasource.dart';
import 'harness_tree_datasource.dart';

/// What the app shows of each project, read in another isolate.
class ProjectOverviewDatasource {
  const ProjectOverviewDatasource(
    this.trackerDatasource,
    this.harnessDatasource,
    this.gitDatasource,
    this.flutterDatasource,
    this.previewDatasource,
    this.iconDatasource,
    this.treeDatasource,
    this.comparisonDatasource,
    this.pubspecDatasource,
    this.remoteDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final GitDatasource gitDatasource;
  final FlutterDatasource flutterDatasource;
  final HarnessPreviewDatasource previewDatasource;
  final ProjectIconDatasource iconDatasource;
  final HarnessTreeDatasource treeDatasource;
  final HarnessComparisonDatasource comparisonDatasource;
  final PubspecDatasource pubspecDatasource;
  final GitRemoteDatasource remoteDatasource;
  final IsolateDatasource isolateDatasource;

  /// How many of [sessionDirectories], where Claude is working, are in each
  /// project is counted too.
  Future<List<ProjectOverviewEntity>> getOverviews(
    List<String> sessionDirectories,
  ) => isolateDatasource.run(() => _readOverviews(sessionDirectories));

  Future<ProjectDetailEntity?> getDetail(String name) =>
      isolateDatasource.run(() => _readDetail(name));

  Future<List<ProjectIdentityEntity>> getIdentities() =>
      isolateDatasource.run(_readIdentities);

  Future<List<ProjectIdentityEntity>> _readIdentities() async {
    final projects = await trackerDatasource.getProjects();
    final iconDirectories = await _iconComparisonDirectories(projects);

    return [
      for (final project in projects)
        ProjectIdentityEntity(
          name: project.name,
          path: project.path,
          description:
              (await pubspecDatasource.readRoot(project.path))?.description ??
              '',
          icon: await _iconOf(project.path, [
            for (final directory in iconDirectories)
              if (directory != project.path) directory,
          ]),
        ),
    ];
  }

  Future<List<ProjectOverviewEntity>> _readOverviews(
    List<String> sessionDirectories,
  ) async {
    final projects = await trackerDatasource.getProjects();
    final tree = await treeDatasource.getTree(projects);
    final iconDirectories = await _iconComparisonDirectories(projects);

    return [
      for (final project in projects)
        await _overviewOf(
          project,
          await treeDatasource.lineageOf(project, tree),
          sessionDirectories,
          iconDirectories,
        ),
    ];
  }

  Future<ProjectDetailEntity?> _readDetail(String name) async {
    final projects = await trackerDatasource.getProjects();
    final project = projects
        .where((project) => project.name == name)
        .firstOrNull;

    if (project == null) {
      return null;
    }

    final tree = await treeDatasource.getTree(projects);
    final lineage = await treeDatasource.lineageOf(project, tree);
    final projectFiles = await harnessDatasource.harnessFilesByRelativePath(
      project.path,
    );

    return ProjectDetailEntity(
      project: project,
      harness: await harnessDatasource.getHarness(project.path),
      lineage: lineage,
      tree: tree,
      baseComparison: await _baseComparison(lineage, projectFiles),
      preview: await _previewOf(project.name, projectFiles),
      description:
          (await pubspecDatasource.readRoot(project.path))?.description ?? '',
      icon: await _iconOf(project.path, [
        for (final directory in await _iconComparisonDirectories(projects))
          if (directory != project.path) directory,
      ]),
    );
  }

  Future<ProjectOverviewEntity> _overviewOf(
    TrackedProjectEntity project,
    ProjectLineageEntity lineage,
    List<String> sessionDirectories,
    List<String> iconDirectories,
  ) async {
    return ProjectOverviewEntity(
      project: project,
      harness: await harnessDatasource.getHarness(project.path),
      lineage: lineage,
      workingTree: await gitDatasource.workingTree(project.path),
      remoteUrl: await remoteDatasource.remoteUrl(project.path),
      liveAgents: sessionDirectories
          .where(
            (directory) =>
                directory == project.path ||
                directory.startsWith('${project.path}/'),
          )
          .length,
      isFlutterProject: await flutterDatasource.isFlutterProject(project.path),
      icon: await _iconOf(project.path, [
        for (final directory in iconDirectories)
          if (directory != project.path) directory,
      ]),
    );
  }

  Future<Uint8List?> _iconOf(
    String projectPath,
    List<String> otherDirectories,
  ) async {
    for (final relative in await iconDatasource.iconCandidates(projectPath)) {
      final isStock = await _isSharedWithAnother(
        projectPath,
        relative,
        otherDirectories,
      );

      if (isStock == false) {
        return iconDatasource.readIcon(projectPath, relative);
      }
    }

    return null;
  }

  Future<bool> _isSharedWithAnother(
    String projectPath,
    String relative,
    List<String> otherDirectories,
  ) async {
    final size = await iconDatasource.iconSize(projectPath, relative);
    Uint8List? bytes;

    for (final otherDirectory in otherDirectories) {
      final hasSameSize =
          await iconDatasource.iconSize(otherDirectory, relative) == size;

      if (hasSameSize == false) {
        continue;
      }

      bytes ??= await iconDatasource.readIcon(projectPath, relative);

      if (_sameBytes(
        bytes,
        await iconDatasource.readIcon(otherDirectory, relative),
      )) {
        return true;
      }
    }

    return false;
  }

  Future<List<String>> _iconComparisonDirectories(
    List<TrackedProjectEntity> projects,
  ) async => [
    for (final project in projects) project.path,

    for (final setup in await trackerDatasource.getSetups())
      setup.templateDirectory,
  ];

  bool _sameBytes(Uint8List bytes, Uint8List otherBytes) {
    if (bytes.length != otherBytes.length) {
      return false;
    }

    for (var index = 0; index < bytes.length; index++) {
      if (bytes[index] != otherBytes[index]) {
        return false;
      }
    }

    return true;
  }

  Future<BaseComparisonEntity?> _baseComparison(
    ProjectLineageEntity lineage,
    Map<String, String> projectFiles,
  ) async {
    final setup = lineage.setup;

    if (setup == null) {
      return null;
    }

    return BaseComparisonEntity(
      baseName: setup.name,
      baseDirectory: setup.templateDirectory,
      differences: await comparisonDatasource.compare(
        fromByRelativePath: await harnessDatasource.harnessFilesByRelativePath(
          setup.templateDirectory,
        ),
        toByRelativePath: projectFiles,
      ),
    );
  }

  Future<HarnessPreviewEntity?> _previewOf(
    String projectName,
    Map<String, String> projectFiles,
  ) async {
    final status = await previewDatasource.status(projectName);

    if (status == null) {
      return null;
    }

    final previewFiles = await previewDatasource.previewFiles(projectName);

    return HarnessPreviewEntity(
      status: status.status,
      summary: status.summary,
      updatedAt: status.updatedAt,
      directory: previewDatasource.previewDirectory(projectName),
      changes: await comparisonDatasource.compare(
        fromByRelativePath: {
          for (final path in previewFiles.keys) path: ?projectFiles[path],
        },
        toByRelativePath: previewFiles,
      ),
    );
  }
}
