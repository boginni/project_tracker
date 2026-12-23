import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/repositories/desktop_repository.dart';
import '../datasources/desktop_datasource.dart';
import '../datasources/folder_picker_datasource.dart';

class DesktopRepositoryImpl implements DesktopRepository {
  final DesktopDatasource datasource;
  final FolderPickerDatasource folderPickerDatasource;

  const DesktopRepositoryImpl(this.datasource, this.folderPickerDatasource);

  @override
  Future<Result<void>> openInAndroidStudio(String folder) async {
    try {
      await datasource.openInAndroidStudio(folder);
      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> openInFiles(String folder) async {
    try {
      await datasource.openInFiles(folder);
      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> openInTerminal(String folder) async {
    try {
      await datasource.openInTerminal(folder);
      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> openFile(String path) async {
    try {
      await datasource.openFile(path);
      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String?>> pickFolder() async {
    try {
      return Result.success(await folderPickerDatasource.pickFolder());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
