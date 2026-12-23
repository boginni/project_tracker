import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/git_remote_entity.dart';

abstract interface class GitRemoteRepository {
  Future<Result<List<GitRemoteEntity>>> getRemotes(String projectPath);

  Future<Result<void>> addRemote(String projectPath, GitRemoteEntity remote);

  /// Renames the remote [oldName] of [projectPath] and sets its URL.
  Future<Result<void>> updateRemote(
    String projectPath,
    String oldName,
    GitRemoteEntity remote,
  );

  Future<Result<void>> removeRemote(String projectPath, String name);
}
