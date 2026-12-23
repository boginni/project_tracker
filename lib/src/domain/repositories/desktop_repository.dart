import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class DesktopRepository {
  Future<Result<void>> openInAndroidStudio(String folder);

  Future<Result<void>> openInFiles(String folder);

  Future<Result<void>> openInTerminal(String folder);

  Future<Result<void>> openFile(String path);

  Future<Result<String?>> pickFolder();
}
