import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';

import '../dto/entities/account_project_entity.dart';

abstract interface class AccountProjectRepository {
  Future<Result<List<AccountProjectEntity>>> getProjects();

  Future<Result<void>> saveLocalProjects();

  /// Clones each of [projects] into the projects folder and tracks it.
  ///
  /// Each of [projects] gets a [GitActionResultEntity], so one failure
  /// doesn't stop the rest.
  Future<Result<List<GitActionResultEntity>>> cloneProjects(
    List<AccountProjectEntity> projects,
  );
}
