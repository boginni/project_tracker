import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/repositories/secrets_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import 'secrets_direction_enum.dart';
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

  Future<void> transfer(
    List<ProjectIdentityEntity> projects,
    SecretsDirectionEnum direction,
  ) async {
    if (store.isBusy) {
      return;
    }

    store
      ..direction = direction
      ..transfers = const []
      ..failure = null
      ..isBusy = true;

    final keyPath = settings.get(ProjectTrackerSettings.secretsKeyPath);
    final result = await switch (direction) {
      SecretsDirectionEnum.push => repository.pushSecrets(
        projects,
        keyPath: keyPath,
      ),
      SecretsDirectionEnum.pull => repository.pullSecrets(
        projects,
        keyPath: keyPath,
      ),
    };

    store.isBusy = false;

    if (result.isFailure) {
      store.failure = result.failure;

      return;
    }

    store.transfers = result.success;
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
