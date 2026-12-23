import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/project_identity_entity.dart';
import '../dto/entities/secrets_transfer_entity.dart';

abstract interface class SecretsRepository {
  Future<Result<List<SecretsTransferEntity>>> pushSecrets(
    List<ProjectIdentityEntity> projects, {
    required String? keyPath,
  });

  Future<Result<List<SecretsTransferEntity>>> pullSecrets(
    List<ProjectIdentityEntity> projects, {
    required String? keyPath,
  });

  Future<Result<List<String>>> getSecretPaths(String projectPath);

  Future<Result<String?>> pickKeyFile();

  Future<Result<String?>> createKeyFile();
}
