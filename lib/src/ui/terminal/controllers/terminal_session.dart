import 'dart:async';

import 'package:xterm/xterm.dart' show Terminal;

import '../../../domain/dto/entities/terminal_process_entity.dart';

class TerminalSession {
  TerminalSession({
    required this.id,
    required this.title,
    required this.process,
  });

  final String id;
  final String title;
  final TerminalProcessEntity process;
  final terminal = Terminal(maxLines: 10000);

  StreamSubscription<String>? _outputSubscription;

  void start({required void Function(int exitCode) onExit}) {
    terminal.onOutput = process.write;
    terminal.onResize = (width, height, pixelWidth, pixelHeight) {
      process.resize(columns: width, rows: height);
    };
    _outputSubscription = process.output.listen(terminal.write);
    unawaited(process.exitCode.then(onExit));
  }

  Future<void> dispose() async {
    process.kill();
    await _outputSubscription?.cancel();
  }
}
