import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_secrets_entity.dart';
import '../../../domain/dto/entities/secrets_transfer_entity.dart';
import '../../../domain/repositories/secrets_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import 'secrets_action_enum.dart';
import 'secrets_store.dart';

class SecretsController {
  const SecretsController(
    this.repository,
    this.settings, {
    required this.store,
  });

  final SecretsRepository repository;
  final Settings settings;
  final SecretsStore store;

  /// Opens the dialog for [projects]; [isBulk] lists them instead of files.
  Future<void> open(
    List<ProjectIdentityEntity> projects, {
    required bool isBulk,
  }) async {
    store
      ..projects = projects
      ..isBulk = isBulk
      ..runningAction = null
      ..lastAction = null
      ..transfers = const []
      ..actionFailure = null
      ..isChecking = false
      ..unsavedByProject = null
      ..state = SecretsStoreState.loading();

    await reload();
  }

  Future<void> reload() async {
    final result = await repository.getProjectSecrets(store.projects);

    if (result.isFailure) {
      store.state = SecretsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = SecretsStoreState.success(result.success);
  }

  /// QUIRK: opened for many, projects with changed files are left out.
  List<ProjectIdentityEntity> targetsOf(SecretsActionEnum action) {
    final secrets = switch (store.state) {
      SecretsStoreSuccessState(:final secrets) => secrets,
      _ => const <ProjectSecretsEntity>[],
    };

    final isSaving = action == SecretsActionEnum.save;
    final isOpenedForOne = store.isBulk == false;
    final targetSecrets = secrets.where(
      (project) => isSaving
          ? project.hasChanges
          : isOpenedForOne || project.hasChanges == false,
    );

    return [for (final project in targetSecrets) project.project];
  }

  Future<void> run(SecretsActionEnum action) async {
    final targets = targetsOf(action);

    if (store.isBusy || targets.isEmpty) {
      return;
    }

    store
      ..runningAction = action
      ..transfers = const []
      ..actionFailure = null;

    final keyPath = settings.get(ProjectTrackerSettings.secretsKeyPath);
    final result = await switch (action) {
      SecretsActionEnum.push => repository.pushSecrets(
        targets,
        keyPath: keyPath,
      ),
      SecretsActionEnum.pull => repository.pullSecrets(
        targets,
        keyPath: keyPath,
      ),
      SecretsActionEnum.install => repository.installSecrets(targets),
      SecretsActionEnum.save => _saveChanges(),
    };

    store
      ..runningAction = null
      ..lastAction = action;

    if (result.isFailure) {
      store.actionFailure = result.failure;
    } else {
      store.transfers = result.success;
    }

    await reload();
  }

  Future<Result<List<SecretsTransferEntity>>> _saveChanges() async {
    final transfers = <SecretsTransferEntity>[];

    if (store.state case SecretsStoreSuccessState(:final secrets)) {
      for (final project in secrets.where((project) => project.hasChanges)) {
        final paths = project.changedPaths;
        final result = await repository.saveSecrets(
          project.project.path,
          paths,
        );

        transfers.add(
          SecretsTransferEntity(
            projectName: project.project.name,
            fileCount: result.isFailure ? 0 : paths.length,
            failure: result.isFailure ? result.failure : null,
          ),
        );
      }
    }

    return Result.success(transfers);
  }

  Future<void> check() async {
    if (store.isBusy) {
      return;
    }

    store.isChecking = true;

    final unsaved = <String, List<String>>{};

    for (final project in store.projects) {
      final result = await repository.findUnsavedSecrets(project.path);

      if (result.isFailure) {
        store
          ..isChecking = false
          ..actionFailure = result.failure;

        return;
      }

      unsaved[project.path] = result.success;
    }

    store
      ..isChecking = false
      ..unsavedByProject = unsaved;
  }

  /// Saves the files the check found at [paths] into `secrets/`.
  Future<void> addUnsaved(
    ProjectIdentityEntity project,
    List<String> paths,
  ) async {
    final result = await repository.saveSecrets(project.path, paths);

    if (result.isFailure) {
      store.actionFailure = result.failure;

      return;
    }

    final unsaved = {...?store.unsavedByProject};

    final previousPaths = unsaved[project.path] ?? const <String>[];

    unsaved[project.path] = previousPaths
        .where((path) => paths.contains(path) == false)
        .toList();
    store.unsavedByProject = unsaved;
    await reload();
  }

  Future<void> pickKey() async {
    final result = await repository.pickKeyFile();

    if (result.isFailure) {
      result.failure.throwError();
    }

    if (result.success case final path?) {
      settings.set(ProjectTrackerSettings.secretsKeyPath, path);
    }
  }

  Future<void> createKey() async {
    final result = await repository.createKeyFile();

    if (result.isFailure) {
      result.failure.throwError();
    }

    if (result.success case final path?) {
      settings.set(ProjectTrackerSettings.secretsKeyPath, path);
    }
  }
}
