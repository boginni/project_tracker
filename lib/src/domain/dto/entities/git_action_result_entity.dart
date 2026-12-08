class GitActionResultEntity {
  final String projectName;
  final bool isSuccess;
  final String output;

  const GitActionResultEntity({
    required this.projectName,
    required this.isSuccess,
    this.output = '',
  });
}
