import 'dart:async';

import 'package:project_tracker/src/domain/dto/entities/terminal_process_entity.dart';

class FakeTerminalProcess implements TerminalProcessEntity {
  @override
  int get pid => 4242;

  final outputController = StreamController<String>.broadcast();
  final exitCompleter = Completer<int>();
  final written = <String>[];
  (int, int)? lastSize;
  bool killed = false;

  @override
  Stream<String> get output => outputController.stream;

  @override
  Future<int> get exitCode => exitCompleter.future;

  @override
  void write(String data) => written.add(data);

  @override
  void resize({required int columns, required int rows}) {
    lastSize = (columns, rows);
  }

  @override
  void kill() => killed = true;
}
