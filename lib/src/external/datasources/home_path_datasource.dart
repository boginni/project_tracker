import 'dart:io';

import '../../domain/environment_settings.dart';

/// QUIRK: expands `~/` in `.env` folders; Finder starts apps in `/`.
class HomePathDatasource {
  const HomePathDatasource();

  /// Where the app was started and where its program is.
  ///
  /// `flutter run` builds inside the repository, so one of them is in it.
  List<String> get runningFolders => [
    Directory.current.path,
    File(Platform.resolvedExecutable).parent.path,
  ];

  String expand(String path) {
    final home = Platform.environment['HOME'] ?? '';
    final isHomePath = path == '~' || path.startsWith('~/');

    return isHomePath && home.isNotEmpty ? '$home${path.substring(1)}' : path;
  }

  /// Writes [path] under the home folder as `~/…`, the same on every machine.
  String shorten(String path) {
    final home = Platform.environment['HOME'] ?? '';
    final isUnderHome = home.isNotEmpty && path.startsWith('$home/');

    return isUnderHome ? '~${path.substring(home.length)}' : path;
  }

  EnvironmentSettings expandFoldersOf(EnvironmentSettings environment) {
    return EnvironmentSettings(
      harnessHistoryDirectory: expand(environment.harnessHistoryDirectory),
      claudeDirectory: expand(environment.claudeDirectory),
      androidStudioCommand: environment.androidStudioCommand,
      isProduction: environment.isProduction,
      firebaseApiKey: environment.firebaseApiKey,
      firebaseProjectId: environment.firebaseProjectId,
      authEmulatorHost: environment.authEmulatorHost,
      firestoreEmulatorHost: environment.firestoreEmulatorHost,
    );
  }
}
