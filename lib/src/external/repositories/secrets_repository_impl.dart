import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/project_identity_entity.dart';
import '../../domain/dto/entities/project_secrets_entity.dart';
import '../../domain/dto/entities/secrets_transfer_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/secrets_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/secret_files_datasource.dart';
import '../datasources/secrets_check_datasource.dart';
import '../datasources/secrets_cipher_datasource.dart';
import '../datasources/secrets_key_datasource.dart';
import '../dto/models/records/secret_file_record.dart';
import '../dto/models/secret_model.dart';

class SecretsRepositoryImpl implements SecretsRepository {
  const SecretsRepositoryImpl(
    this.firestoreDatasource,
    this.filesDatasource,
    this.cipherDatasource,
    this.keyDatasource,
    this.checkDatasource,
  );

  final FirestoreDatasource firestoreDatasource;
  final SecretFilesDatasource filesDatasource;
  final SecretsCipherDatasource cipherDatasource;
  final SecretsKeyDatasource keyDatasource;
  final SecretsCheckDatasource checkDatasource;

  @override
  Future<Result<List<SecretsTransferEntity>>> pushSecrets(
    List<ProjectIdentityEntity> projects, {
    required String? keyPath,
  }) async {
    try {
      if (keyPath == null) {
        throw const SecretsKeyNotChosenFailure();
      }

      final keyBytes = await keyDatasource.read(keyPath);
      final userId = await firestoreDatasource.currentUserId();
      final transfers = <SecretsTransferEntity>[];

      for (final project in projects) {
        try {
          final files = await filesDatasource.read(project.path);

          for (final file in files) {
            final secret = SecretModel(
              path: file.path,
              secret: await cipherDatasource.encrypt(file.bytes, keyBytes),
            );

            await firestoreDatasource.setDocument(
              '${'users/$userId/projects/${Uri.encodeComponent(project.name)}/secrets'}/${secret.documentId}',
              secret.toFirestore(),
            );
          }

          transfers.add(
            SecretsTransferEntity(
              projectName: project.name,
              fileCount: files.length,
            ),
          );
        } on Failure catch (failure) {
          transfers.add(
            SecretsTransferEntity(projectName: project.name, failure: failure),
          );
        }
      }

      return Result.success(transfers);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<SecretsTransferEntity>>> pullSecrets(
    List<ProjectIdentityEntity> projects, {
    required String? keyPath,
  }) async {
    try {
      if (keyPath == null) {
        throw const SecretsKeyNotChosenFailure();
      }

      final keyBytes = await keyDatasource.read(keyPath);
      final userId = await firestoreDatasource.currentUserId();
      final transfers = <SecretsTransferEntity>[];

      for (final project in projects) {
        try {
          final documents = await firestoreDatasource.listDocuments(
            'users/$userId/projects/${Uri.encodeComponent(project.name)}/secrets',
          );
          final secrets = documents
              .map(SecretModel.fromFirestore)
              .where((secret) => secret.path.isNotEmpty)
              .toList();

          if (secrets.isEmpty) {
            throw const NoSavedSecretsFailure();
          }

          for (final secret in secrets) {
            await filesDatasource.write(
              project.path,
              SecretFileRecord(
                path: secret.path,
                bytes: await cipherDatasource.decrypt(secret.secret, keyBytes),
              ),
            );
          }

          transfers.add(
            SecretsTransferEntity(
              projectName: project.name,
              fileCount: secrets.length,
            ),
          );
        } on Failure catch (failure) {
          transfers.add(
            SecretsTransferEntity(projectName: project.name, failure: failure),
          );
        }
      }

      return Result.success(transfers);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<String>>> getSecretPaths(String projectPath) async {
    try {
      return Result.success(await filesDatasource.listPaths(projectPath));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<ProjectSecretsEntity>>> getProjectSecrets(
    List<ProjectIdentityEntity> projects,
  ) async {
    try {
      return Result.success([
        for (final project in projects)
          ProjectSecretsEntity(
            project: project,
            files: await checkDatasource.statusesOf(project.path),
          ),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<SecretsTransferEntity>>> installSecrets(
    List<ProjectIdentityEntity> projects,
  ) async {
    try {
      final transfers = <SecretsTransferEntity>[];

      for (final project in projects) {
        try {
          transfers.add(
            SecretsTransferEntity(
              projectName: project.name,
              fileCount: await filesDatasource.install(project.path),
            ),
          );
        } on Failure catch (failure) {
          transfers.add(
            SecretsTransferEntity(projectName: project.name, failure: failure),
          );
        }
      }

      return Result.success(transfers);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> saveSecrets(
    String projectPath,
    List<String> paths,
  ) async {
    try {
      await filesDatasource.save(projectPath, paths);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<String>>> findUnsavedSecrets(String projectPath) async {
    try {
      return Result.success(await checkDatasource.findUnsaved(projectPath));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String?>> pickKeyFile() async {
    try {
      return Result.success(await keyDatasource.pick());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String?>> createKeyFile() async {
    try {
      final keyBytes = await cipherDatasource.newKey();

      return Result.success(await keyDatasource.save(keyBytes));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
