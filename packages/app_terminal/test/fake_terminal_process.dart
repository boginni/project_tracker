import 'dart:async';

import 'package:app_terminal/app_terminal.dart';

class FakeTerminalProcess implements TerminalProcess {
  @override
  int get pid => 4242;

  final outputController = StreamController<String>.broadcast();
  final exitCompleter = Completer<int>();
  final written = <String>[];
  final sizes = <(int, int)>[];
  bool killed = false;

  @override
  Stream<String> get output => outputController.stream;

  @override
  Future<int> get exitCode => exitCompleter.future;

  @override
  void write(String data) => written.add(data);

  @override
  void resize({required int columns, required int rows}) {
    sizes.add((columns, rows));
  }

  @override
  void kill() => killed = true;
}
