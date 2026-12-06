import 'dart:io';

import 'package:flutter_pty/flutter_pty.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/entities/terminal_process_entity.dart';
import '../../domain/dto/params/start_terminal_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import 'pty_terminal_process.dart';

class TerminalDatasource {
  final String trackerDirectory;

  const TerminalDatasource(this.trackerDirectory);

  Future<TerminalProcessEntity> start(StartTerminalParamsEntity params) async {
    final workingDirectory =
        params.workingDirectory ?? p.dirname(p.absolute(trackerDirectory));

    if (!Directory(workingDirectory).existsSync()) {
      throw ProjectFolderNotFoundFailure(workingDirectory, StackTrace.current);
    }

    final process = PtyTerminalProcess(
      Pty.start(
        Platform.environment['SHELL'] ?? '/bin/bash',
        arguments: ['-l'],
        workingDirectory: workingDirectory,
        environment: {'TERM': 'xterm-256color', 'COLORTERM': 'truecolor'},
      ),
    );

    if (params.initialCommand case final command?) {
      process.write('$command\r');
    }

    return process;
  }
}
