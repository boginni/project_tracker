import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';

import '../dto/entities/account_project_entity.dart';
import '../dto/entities/clone_progress_entity.dart';

abstract interface class AccountProjectRepository {
  Future<Result<List<AccountProjectEntity>>> getProjects();

  Future<Result<void>> saveLocalProjects();

  /// Tracks each of [projects] without cloning it.
  Future<Result<void>> addProjects(List<AccountProjectEntity> projects);

  /// Clones each of [projects] into the projects folder and tracks it.
  ///
  /// Each of [projects] gets a [GitActionResultEntity], so one failure
  /// doesn't stop the rest.
  Future<Result<List<GitActionResultEntity>>> cloneProjects(
    List<AccountProjectEntity> projects,
  );

  /// Emits before each clone and once more when all are done.
  ///
  /// QUIRK: a project without a saved remote fails with no output.
  Stream<Result<CloneProgressEntity>> cloneTrackedProjects(
    List<String> projectNames,
  );
}
