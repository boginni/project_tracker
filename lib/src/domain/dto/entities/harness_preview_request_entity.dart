class HarnessPreviewRequestEntity {
  final String projectName;
  final String projectPath;
  final String baseDirectory;
  final String? groupClaudeMdPath;
  final String previewDirectory;
  final String statusFilePath;

  const HarnessPreviewRequestEntity({
    required this.projectName,
    required this.projectPath,
    required this.baseDirectory,
    required this.previewDirectory,
    required this.statusFilePath,
    this.groupClaudeMdPath,
  });
}
