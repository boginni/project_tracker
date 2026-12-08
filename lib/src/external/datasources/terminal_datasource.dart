import 'dart:io';

import 'package:app_terminal/app_terminal.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';

class TerminalDatasource {
  final PtyLauncher launcher;
  final String trackerDirectory;

  const TerminalDatasource(this.launcher, this.trackerDirectory);

  Future<TerminalProcess> start(StartTerminalParamsEntity params) async {
    final workingDirectory =
        params.workingDirectory ?? p.dirname(p.absolute(trackerDirectory));

    if (!Directory(workingDirectory).existsSync()) {
      throw ProjectFolderNotFoundFailure(workingDirectory, StackTrace.current);
    }

    return launcher.startShell(
      workingDirectory: workingDirectory,
      initialCommand: params.initialCommand,
    );
  }
}
