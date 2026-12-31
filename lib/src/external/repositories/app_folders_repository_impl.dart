import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/repositories/app_folders_repository.dart';
import '../datasources/app_folders_datasource.dart';
import '../datasources/folder_picker_datasource.dart';

class AppFoldersRepositoryImpl implements AppFoldersRepository {
  const AppFoldersRepositoryImpl(this.pickerDatasource, this.foldersDatasource);

  final FolderPickerDatasource pickerDatasource;
  final AppFoldersDatasource foldersDatasource;

  @override
  Future<Result<String?>> pickTrackerFolder() async {
    try {
      final folder = await pickerDatasource.pickFolder();

      if (folder == null) {
        return const Result.success(null);
      }

      final trackerInside = await foldersDatasource.trackerInside(folder);

      return Result.success(trackerInside ?? folder);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String?>> pickProjectsFolder() async {
    try {
      return Result.success(await pickerDatasource.pickFolder());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
