class RefactorNeedEntity {
  final String summary;
  final int affectedFiles;
  final List<String> examples;
  final String suggestion;

  const RefactorNeedEntity({
    required this.summary,
    required this.affectedFiles,
    required this.examples,
    required this.suggestion,
  });
}
