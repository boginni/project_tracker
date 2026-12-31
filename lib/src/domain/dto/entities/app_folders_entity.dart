class AppFoldersEntity {
  const AppFoldersEntity({
    required this.trackerDirectory,
    required this.projectsDirectory,
    this.chosenTrackerDirectory,
    this.chosenProjectsDirectory,
  });

  final String trackerDirectory;
  final String projectsDirectory;
  final String? chosenTrackerDirectory;
  final String? chosenProjectsDirectory;
}
