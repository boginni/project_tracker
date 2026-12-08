class RunTargetEntity {
  final String projectName;
  final String path;
  final String device;
  final String command;

  const RunTargetEntity({
    required this.projectName,
    required this.path,
    required this.device,
    required this.command,
  });
}
