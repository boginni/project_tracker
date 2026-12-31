import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class AppFoldersRepository {
  Future<Result<String?>> pickTrackerFolder();

  Future<Result<String?>> pickProjectsFolder();
}
