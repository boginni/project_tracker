/// The files a project offers a run option to pick from, relative to its folder.
class RunOptionFilesEntity {
  const RunOptionFilesEntity({
    this.dartFiles = const [],
    this.pythonFiles = const [],
    this.envFiles = const [],
  });

  /// Dart files with a `main` in `lib/`, `bin/` and `tool/`.
  final List<String> dartFiles;

  /// Python files at the root and one folder down.
  final List<String> pythonFiles;

  /// `.env` and `*.env` files at the root.
  final List<String> envFiles;
}
