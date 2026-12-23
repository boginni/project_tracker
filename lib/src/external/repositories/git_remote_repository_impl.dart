import 'dart:io';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/git_remote_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/git_remote_repository.dart';
import '../datasources/git_remote_datasource.dart';

class GitRemoteRepositoryImpl implements GitRemoteRepository {
  const GitRemoteRepositoryImpl(this.datasource);

  final GitRemoteDatasource datasource;

  @override
  Future<Result<List<GitRemoteEntity>>> getRemotes(String projectPath) async {
    try {
      return Result.success(await datasource.remotes(projectPath));
    } on ProcessException catch (error, stackTrace) {
      return Result.failure(GitCommandFailure(error.message, stackTrace));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> addRemote(
    String projectPath,
    GitRemoteEntity remote,
  ) async {
    try {
      await datasource.addRemote(projectPath, remote);

      return const Result.success(null);
    } on ProcessException catch (error, stackTrace) {
      return Result.failure(GitCommandFailure(error.message, stackTrace));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> updateRemote(
    String projectPath,
    String oldName,
    GitRemoteEntity remote,
  ) async {
    try {
      final isRenamed = oldName != remote.name;

      if (isRenamed) {
        await datasource.renameRemote(projectPath, oldName, remote.name);
      }

      await datasource.setRemoteUrl(projectPath, remote);

      return const Result.success(null);
    } on ProcessException catch (error, stackTrace) {
      return Result.failure(GitCommandFailure(error.message, stackTrace));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> removeRemote(String projectPath, String name) async {
    try {
      await datasource.removeRemote(projectPath, name);

      return const Result.success(null);
    } on ProcessException catch (error, stackTrace) {
      return Result.failure(GitCommandFailure(error.message, stackTrace));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
