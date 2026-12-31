import 'package:error_handler_with_result/error_handler_with_result.dart';
import '../dto/models/account_setup_model.dart';
import '../dto/models/account_group_model.dart';
import 'package:feature_git/feature_git.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/entities/account_project_entity.dart';
import '../../domain/dto/entities/clone_progress_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/repositories/account_project_repository.dart';
import '../datasources/account_layers_datasource.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/git_remote_datasource.dart';
import '../datasources/local_project_remotes_datasource.dart';
import '../datasources/tracker_datasource.dart';
import '../dto/models/account_project_model.dart';

class AccountProjectRepositoryImpl implements AccountProjectRepository {
  const AccountProjectRepositoryImpl(
    this.firestoreDatasource,
    this.localDatasource,
    this.remoteDatasource,
    this.trackerDatasource,
    this.layersDatasource, {
    required this.projectsDirectory,
  });

  final FirestoreDatasource firestoreDatasource;
  final LocalProjectRemotesDatasource localDatasource;
  final GitRemoteDatasource remoteDatasource;
  final TrackerDatasource trackerDatasource;
  final AccountLayersDatasource layersDatasource;
  final String projectsDirectory;

  @override
  Future<Result<List<AccountProjectEntity>>> getProjects() async {
    try {
      final userId = await firestoreDatasource.currentUserId();
      final documents = await firestoreDatasource.listDocuments(
        'users/$userId/projects',
      );
      final savedProjects = documents
          .map(AccountProjectModel.fromFirestore)
          .toList();
      final savedNames = {for (final model in savedProjects) model.name};
      final locals = await localDatasource.getProjects();
      final localPathByName = {
        for (final local in locals.where((local) => local.isCloned))
          local.project.name: local.project.path,
      };

      final trackedNames = {for (final local in locals) local.project.name};

      final unsavedLocals = locals.where(
        (local) =>
            local.isCloned && savedNames.contains(local.project.name) == false,
      );

      final projects = [
        for (final model in savedProjects)
          model.toEntity(
            localPath: localPathByName[model.name],
            isTracked: trackedNames.contains(model.name),
          ),

        for (final local in unsavedLocals)
          AccountProjectEntity(
            name: local.project.name,
            remoteUrl: local.remoteUrl,
            setupId: local.project.setupId,
            groupId: local.project.groupId,
            localPath: local.project.path,
            isTracked: true,
          ),
      ]..sort((a, b) => a.name.compareTo(b.name));

      return Result.success(projects);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> saveLocalProjects() async {
    try {
      final userId = await firestoreDatasource.currentUserId();
      final locals = await localDatasource.getProjects();
      final now = DateTime.now();

      for (final local in locals.where((local) => local.isCloned)) {
        final project = local.project;
        final model = AccountProjectModel(
          name: project.name,
          remoteUrl: local.remoteUrl,
          setupId: project.setupId,
          groupId: project.groupId,
          savedAt: now,
        );

        await firestoreDatasource.setDocument(
          'users/$userId/projects/${Uri.encodeComponent(project.name)}',
          model.toFirestore(),
        );
      }

      for (final group in await trackerDatasource.getGroups()) {
        final model = AccountGroupModel(
          id: group.id,
          name: group.name,
          setupId: group.setupId,
          claudeMd: await trackerDatasource.readGroupClaudeMd(group),
          createdAt: group.createdAt,
        );

        await firestoreDatasource.setDocument(
          'users/$userId/groups/${Uri.encodeComponent(group.id)}',
          model.toFirestore(),
        );
      }

      for (final setup in await trackerDatasource.getSetups()) {
        await firestoreDatasource.setDocument(
          'users/$userId/setups/${Uri.encodeComponent(setup.id)}',
          AccountSetupModel.fromEntity(setup).toFirestore(),
        );
      }

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> addProjects(List<AccountProjectEntity> projects) async {
    try {
      final layers = await layersDatasource.restoreLayers(projects);
      final trackedProjects = await trackerDatasource.getProjects();
      final trackedNames = {
        for (final tracked in trackedProjects) tracked.name,
      };
      final newProjects = projects.where(
        (project) => trackedNames.contains(project.name) == false,
      );
      final now = DateTime.now();

      await trackerDatasource.saveProjects([
        ...trackedProjects,

        for (final project in newProjects)
          TrackedProjectEntity(
            name: project.name,
            path: p.join(projectsDirectory, project.name),
            addedAt: now,
            setupId: layers.setupIds.contains(project.setupId)
                ? project.setupId
                : null,
            groupId: layers.groupIds.contains(project.groupId)
                ? project.groupId
                : null,
          ),
      ]);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<GitActionResultEntity>>> cloneProjects(
    List<AccountProjectEntity> projects,
  ) async {
    try {
      final layers = await layersDatasource.restoreLayers(projects);
      final results = <GitActionResultEntity>[];
      final pathByTrackedName = {
        for (final tracked in await trackerDatasource.getProjects())
          tracked.name: tracked.path,
      };

      for (final project in projects) {
        final destination =
            pathByTrackedName[project.name] ??
            p.join(projectsDirectory, project.name);
        final repository = GitRepositoryEntity(
          name: project.name,
          path: destination,
        );
        final remoteUrl = project.remoteUrl;

        if (remoteUrl == null || project.isOnThisMachine) {
          results.add(
            GitActionResultEntity(repository: repository, isSuccess: false),
          );

          continue;
        }

        try {
          await remoteDatasource.clone(remoteUrl, destination);
        } catch (error) {
          results.add(
            GitActionResultEntity(
              repository: repository,
              isSuccess: false,
              output: '$error',
            ),
          );

          continue;
        }

        final trackedProjects = await trackerDatasource.getProjects();
        final isTracked = trackedProjects.any(
          (tracked) => tracked.name == project.name,
        );

        if (isTracked == false) {
          final clonedProject = TrackedProjectEntity(
            name: project.name,
            path: destination,
            addedAt: DateTime.now(),
            setupId: layers.setupIds.contains(project.setupId)
                ? project.setupId
                : null,
            groupId: layers.groupIds.contains(project.groupId)
                ? project.groupId
                : null,
          );

          await trackerDatasource.saveProjects([
            ...trackedProjects,
            clonedProject,
          ]);
        }

        results.add(
          GitActionResultEntity(repository: repository, isSuccess: true),
        );
      }

      return Result.success(results);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Stream<Result<CloneProgressEntity>> cloneTrackedProjects(
    List<String> projectNames,
  ) async* {
    try {
      final userId = await firestoreDatasource.currentUserId();
      final documents = await firestoreDatasource.listDocuments(
        'users/$userId/projects',
      );
      final remoteUrlByName = {
        for (final model in documents.map(AccountProjectModel.fromFirestore))
          model.name: model.remoteUrl,
      };

      final trackedProjects = await trackerDatasource.getProjects();
      final selectedProjects = trackedProjects.where(
        (tracked) => projectNames.contains(tracked.name),
      );
      final missingProjects = <TrackedProjectEntity>[];

      for (final tracked in selectedProjects) {
        final isCloned = await remoteDatasource.isCloned(tracked.path);

        if (isCloned == false) {
          missingProjects.add(tracked);
        }
      }

      final results = <GitActionResultEntity>[];

      for (final tracked in missingProjects) {
        yield Result.success(
          CloneProgressEntity(
            total: missingProjects.length,
            currentProjectName: tracked.name,
            results: [...results],
          ),
        );

        final repository = GitRepositoryEntity(
          name: tracked.name,
          path: tracked.path,
        );
        final remoteUrl = remoteUrlByName[tracked.name];

        if (remoteUrl == null) {
          results.add(
            GitActionResultEntity(repository: repository, isSuccess: false),
          );

          continue;
        }

        try {
          await remoteDatasource.clone(remoteUrl, tracked.path);

          results.add(
            GitActionResultEntity(repository: repository, isSuccess: true),
          );
        } catch (error) {
          results.add(
            GitActionResultEntity(
              repository: repository,
              isSuccess: false,
              output: '$error',
            ),
          );
        }
      }

      yield Result.success(
        CloneProgressEntity(total: missingProjects.length, results: results),
      );
    } catch (e, s) {
      yield Result.failureFromCatch(e, s);
    }
  }
}
