import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_preview_request_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/dto/enums/preview_status_enum.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/harness_preview_repository.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/harness_preview_datasource.dart';
import '../datasources/tracker_datasource.dart';

class HarnessPreviewRepositoryImpl implements HarnessPreviewRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessPreviewDatasource previewDatasource;
  final HarnessHistoryDatasource historyDatasource;

  const HarnessPreviewRepositoryImpl(
    this.trackerDatasource,
    this.previewDatasource,
    this.historyDatasource,
  );

  @override
  Future<Result<HarnessPreviewRequestEntity>> requestPreview(
    String projectName,
  ) async {
    try {
      final project = await _project(projectName);

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      final groups = await trackerDatasource.getGroups();
      final group = groups
          .where((group) => group.id == project.groupId)
          .firstOrNull;
      final setupId = group?.setupId ?? project.setupId;
      final setup = (await trackerDatasource.getSetups())
          .where((setup) => setup.id == setupId)
          .firstOrNull;

      if (setup == null) {
        return Result.failure(
          ProjectHasNoBaseFailure(projectName, StackTrace.current),
        );
      }

      await previewDatasource.startPreview(projectName);

      return Result.success(
        HarnessPreviewRequestEntity(
          projectName: projectName,
          projectPath: project.path,
          baseDirectory: setup.templateDirectory,
          groupClaudeMdPath: group == null
              ? null
              : p.join(group.directory, 'CLAUDE.md'),
          previewDirectory: previewDatasource.filesDirectory(projectName),
          statusFilePath: previewDatasource.statusFilePath(projectName),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> applyPreview(String projectName) async {
    try {
      final projects = await trackerDatasource.getProjects();
      final project = projects
          .where((project) => project.name == projectName)
          .firstOrNull;
      final status = await previewDatasource.status(projectName);

      if (project == null) {
        return Result.failure(
          ProjectNotFoundFailure(projectName, StackTrace.current),
        );
      }

      if (status?.$1 != PreviewStatusEnum.done) {
        return Result.failure(
          PreviewNotReadyFailure(projectName, StackTrace.current),
        );
      }

      await previewDatasource.apply(projectName, project.path);
      final head = await historyDatasource.head();
      await trackerDatasource.saveProjects([
        for (final other in projects)
          other.name == projectName ? other.withHarnessVersion(head) : other,
      ]);
      await previewDatasource.discard(projectName);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> discardPreview(String projectName) async {
    try {
      await previewDatasource.discard(projectName);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<TrackedProjectEntity?> _project(String projectName) async {
    final projects = await trackerDatasource.getProjects();

    return projects.where((project) => project.name == projectName).firstOrNull;
  }
}
