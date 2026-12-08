import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/git_action_result_entity.dart';
import '../dto/entities/project_changes_entity.dart';

abstract interface class ProjectGitRepository {
  Future<Result<List<GitActionResultEntity>>> fetch(List<String> projectNames);

  Future<Result<List<ProjectChangesEntity>>> getChanges(
    List<String> projectNames,
  );

  Future<Result<List<GitActionResultEntity>>> commitAll(
    Map<String, String> messageByProject,
  );
}
