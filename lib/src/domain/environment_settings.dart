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
    this.firebaseApiKey = const String.fromEnvironment('FIREBASE_API_KEY'),
    this.firebaseProjectId = const String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
    ),
    this.authEmulatorHost = const String.fromEnvironment('AUTH_EMULATOR_HOST'),
    this.firestoreEmulatorHost = const String.fromEnvironment(
      'FIRESTORE_EMULATOR_HOST',
    ),
  });

  final String trackerDirectory;

  final String projectsDirectory;

  final String harnessHistoryDirectory;

  final String claudeDirectory;

  final String androidStudioCommand;

  final bool isProduction;

  final String firebaseApiKey;

  final String firebaseProjectId;

  final String authEmulatorHost;

  final String firestoreEmulatorHost;

  /// Whether [firebaseApiKey] and [firebaseProjectId] are both set.
  bool get usesFirebase =>
      firebaseApiKey.isNotEmpty && firebaseProjectId.isNotEmpty;
}
