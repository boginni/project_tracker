import 'dart:io';

import 'package:flutter_pty/flutter_pty.dart';

import 'pty_terminal_process.dart';

class PtyDatasource {
  const PtyDatasource();

  PtyTerminalProcess start(
    String executable, {
    List<String> arguments = const [],
    String? workingDirectory,
    Map<String, String> environment = const {},
  }) {
    return PtyTerminalProcess(
      Pty.start(
        executable,
        arguments: arguments,
        workingDirectory: workingDirectory,
        environment: {
          'TERM': 'xterm-256color',
          'COLORTERM': 'truecolor',
          ...environment,
        },
      ),
    );
  }

  PtyTerminalProcess startShell({
    String? workingDirectory,
    String? initialCommand,
    Map<String, String> environment = const {},
  }) {
    final process = start(
      Platform.environment['SHELL'] ??
          (Platform.isMacOS ? '/bin/zsh' : '/bin/bash'),
      arguments: ['-l'],
      workingDirectory: workingDirectory,
      environment: environment,
    );

    if (initialCommand != null) {
      process.write('$initialCommand\r');
    }

    return process;
  }
}
