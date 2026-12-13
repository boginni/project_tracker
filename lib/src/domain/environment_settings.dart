class EnvironmentSettings {
  const EnvironmentSettings({
    this.trackerDirectory = const String.fromEnvironment(
      'TRACKER_DIRECTORY',
      defaultValue: 'tracker',
    ),
    this.projectsDirectory = const String.fromEnvironment(
      'PROJECTS_DIRECTORY',
    ),
    this.harnessHistoryDirectory = const String.fromEnvironment(
      'HARNESS_HISTORY_DIRECTORY',
    ),
    this.claudeDirectory = const String.fromEnvironment(
      'CLAUDE_DIRECTORY',
    ),
    this.androidStudioCommand = const String.fromEnvironment(
      'ANDROID_STUDIO_COMMAND',
      defaultValue: 'android-studio',
    ),
    this.isProduction = const bool.fromEnvironment('IS_PRODUCTION'),
  });

  final String trackerDirectory;

  final String projectsDirectory;

  final String harnessHistoryDirectory;

  final String claudeDirectory;

  final String androidStudioCommand;

  final bool isProduction;
}
