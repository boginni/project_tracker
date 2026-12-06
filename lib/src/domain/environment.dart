final class Environment {
  const Environment._();

  static const String trackerDirectory = String.fromEnvironment(
    'TRACKER_DIRECTORY',
    defaultValue: 'tracker',
  );

  static const String projectsDirectory = String.fromEnvironment(
    'PROJECTS_DIRECTORY',
  );

  static const String harnessHistoryDirectory = String.fromEnvironment(
    'HARNESS_HISTORY_DIRECTORY',
  );

  static const String claudeDirectory = String.fromEnvironment(
    'CLAUDE_DIRECTORY',
  );

  static const String androidStudioCommand = String.fromEnvironment(
    'ANDROID_STUDIO_COMMAND',
    defaultValue: 'android-studio',
  );

  static const bool isProduction = bool.fromEnvironment('IS_PRODUCTION');
}
