abstract interface class TerminalProcessEntity {
  int get pid;

  Stream<String> get output;

  Future<int> get exitCode;

  void write(String data);

  void resize({required int columns, required int rows});

  void kill();
}
