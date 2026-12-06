import 'dart:io';

import '../../domain/failures/tracker_failures.dart';

class DesktopDatasource {
  final String androidStudioCommand;

  const DesktopDatasource(this.androidStudioCommand);

  Future<void> openInAndroidStudio(String folder) async {
    if (!Directory(folder).existsSync()) {
      throw ProjectFolderNotFoundFailure(folder, StackTrace.current);
    }

    await Process.start(
      androidStudioCommand,
      [folder],
      mode: ProcessStartMode.detached,
    );
  }

  Future<void> openFile(String path) async {
    if (!File(path).existsSync()) {
      throw ProjectFolderNotFoundFailure(path, StackTrace.current);
    }

    await Process.start(
      'xdg-open',
      [path],
      mode: ProcessStartMode.detached,
    );
  }
}
