import 'dart:io';

import '../../domain/failures/tracker_failures.dart';

class DesktopDatasource {
  final String androidStudioCommand;

  const DesktopDatasource(this.androidStudioCommand);

  Future<void> openInAndroidStudio(String folder) async {
    if (await Directory(folder).exists() == false) {
      throw ProjectFolderNotFoundFailure(folder, StackTrace.current);
    }

    await Process.start(
      androidStudioCommand,
      [folder],
      mode: ProcessStartMode.detached,
    );
  }

  Future<void> openFile(String path) async {
    if (await File(path).exists() == false) {
      throw ProjectFolderNotFoundFailure(path, StackTrace.current);
    }

    await Process.start(
      'xdg-open',
      [path],
      mode: ProcessStartMode.detached,
    );
  }
}
