import 'dart:io';

import '../../domain/failures/tracker_failures.dart';

/// QUIRK: macOS opens through `open`, Linux through `xdg-open`.

class DesktopDatasource {
  final String androidStudioCommand;

  const DesktopDatasource(this.androidStudioCommand);

  Future<void> openInAndroidStudio(String folder) async {
    if (await Directory(folder).exists() == false) {
      throw ProjectFolderNotFoundFailure(folder, StackTrace.current);
    }

    final isMacAndroidStudio =
        Platform.isMacOS && androidStudioCommand == 'android-studio';

    await Process.start(
      isMacAndroidStudio ? 'open' : androidStudioCommand,
      [
        if (isMacAndroidStudio) ...['-a', 'Android Studio'],
        folder,
      ],
      mode: ProcessStartMode.detached,
    );
  }

  Future<void> openInFiles(String folder) async {
    if (await Directory(folder).exists() == false) {
      throw ProjectFolderNotFoundFailure(folder, StackTrace.current);
    }

    await Process.start(
      Platform.isMacOS ? 'open' : 'xdg-open',
      [folder],
      mode: ProcessStartMode.detached,
    );
  }

  Future<void> openInTerminal(String folder) async {
    if (await Directory(folder).exists() == false) {
      throw ProjectFolderNotFoundFailure(folder, StackTrace.current);
    }

    await Process.start(
      Platform.isMacOS ? 'open' : 'xdg-terminal-exec',
      Platform.isMacOS ? ['-a', 'Terminal', folder] : ['--dir=$folder'],
      mode: ProcessStartMode.detached,
    );
  }

  Future<void> openFile(String path) async {
    if (await File(path).exists() == false) {
      throw ProjectFolderNotFoundFailure(path, StackTrace.current);
    }

    await Process.start(
      Platform.isMacOS ? 'open' : 'xdg-open',
      [path],
      mode: ProcessStartMode.detached,
    );
  }
}
