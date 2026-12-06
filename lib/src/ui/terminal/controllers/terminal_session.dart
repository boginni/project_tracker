import 'dart:async';

import 'package:xterm/xterm.dart' show Terminal;

import '../../../domain/dto/entities/terminal_process_entity.dart';

class TerminalSession {
  TerminalSession({
    required this.id,
    required this.title,
    required this.process,
    required void Function(int exitCode) onExit,
  }) : terminal = Terminal(maxLines: 10000) {
    terminal.onOutput = process.write;
    terminal.onResize = (width, height, pixelWidth, pixelHeight) {
      process.resize(columns: width, rows: height);
    };
    _outputSubscription = process.output.listen(terminal.write);
    unawaited(process.exitCode.then(onExit));
  }

  final String id;
  final String title;
  final TerminalProcessEntity process;
  final Terminal terminal;

  late final StreamSubscription<String> _outputSubscription;

  Future<void> dispose() async {
    process.kill();
    await _outputSubscription.cancel();
  }
}
