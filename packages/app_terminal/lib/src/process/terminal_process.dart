abstract interface class TerminalProcess {
  int get pid;

  Stream<String> get output;

  Future<int> get exitCode;

  void write(String input);

  void resize({required int columns, required int rows});

  void kill();
}
