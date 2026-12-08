import 'package:flutter_pty/flutter_pty.dart';

import 'pty_terminal_process.dart';

class PtyLauncher {
  const PtyLauncher();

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
}
