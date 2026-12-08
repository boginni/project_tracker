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

    final process = launcher.start(
      Platform.environment['SHELL'] ?? '/bin/bash',
      arguments: ['-l'],
      workingDirectory: workingDirectory,
    );

    if (params.initialCommand case final command?) {
      process.write('$command\r');
    }

    return process;
  }
}
