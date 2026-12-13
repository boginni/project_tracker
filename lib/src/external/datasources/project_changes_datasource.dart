import '../../domain/dto/entities/git_action_result_entity.dart';
import '../../domain/dto/entities/project_changes_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import 'isolate_datasource.dart';
import 'git_datasource.dart';
import 'tracker_datasource.dart';

/// What is uncommitted in each project, and what git answered.
class ProjectChangesDatasource {
  const ProjectChangesDatasource(
    this.trackerDatasource,
    this.gitDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final GitDatasource gitDatasource;
  final IsolateDatasource isolateDatasource;

  Future<List<TrackedProjectEntity>> getProjects(List<String> names) async {
    final projects = await trackerDatasource.getProjects();

    return [
      for (final name in names)
        ?projects.where((project) => project.name == name).firstOrNull,
    ];
  }

  Future<List<ProjectChangesEntity>> getChanges(List<String> projectNames) =>
      isolateDatasource.run(() => _readChanges(projectNames));

  Future<List<ProjectChangesEntity>> _readChanges(
    List<String> projectNames,
  ) async => [
    for (final project in await getProjects(projectNames))
      await _changesOf(project),
  ];

  Future<ProjectChangesEntity> _changesOf(TrackedProjectEntity project) async {
    final workingTree = await gitDatasource.workingTree(project.path);

    if (workingTree == null) {
      return ProjectChangesEntity(project: project);
    }

    return ProjectChangesEntity(
      project: project,
      workingTree: workingTree,
      diffs: await gitDatasource.diff(project.path),
      untrackedPaths: [
        for (final file in workingTree.files)
          if (file.isUntracked) file.path,
      ],
    );
  }

  Future<GitActionResultEntity> runAction(
    TrackedProjectEntity project,
    Future<String> Function() action,
  ) async {
    try {
      return GitActionResultEntity(
        projectName: project.name,
        isSuccess: true,
        output: await action(),
      );
    } catch (e) {
      return GitActionResultEntity(
        projectName: project.name,
        isSuccess: false,
        output: e.toString(),
      );
    }
  }
}
