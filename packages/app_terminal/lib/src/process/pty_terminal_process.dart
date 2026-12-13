import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_pty/flutter_pty.dart';

import 'terminal_process.dart';

class PtyTerminalProcess implements TerminalProcess {
  PtyTerminalProcess(this.pty);

  final Pty pty;

  @override
  int get pid => pty.pid;

  @override
  late final Stream<String> output = pty.output
      .cast<List<int>>()
      .transform(const Utf8Decoder(allowMalformed: true))
      .asBroadcastStream();

  @override
  Future<int> get exitCode => pty.exitCode;

  @override
  void write(String data) {
    pty.write(Uint8List.fromList(utf8.encode(data)));
  }

  @override
  void resize({required int columns, required int rows}) {
    pty.resize(rows, columns);
  }

  /// With SIGHUP, what a closing terminal sends: it ends an interactive shell
  /// and its jobs, while SIGTERM is ignored.
  @override
  void kill() {
    pty.kill(ProcessSignal.sighup);
  }
}
