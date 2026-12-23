import 'dart:io';

import 'package:path/path.dart' as p;

/// This app's repository: the folder holding `tracker/` and `install.sh`.
class AppInstallDatasource {
  const AppInstallDatasource(
    this.trackerDirectory, {
    this.scriptName = 'install.sh',
  });

  final String trackerDirectory;

  final String scriptName;

  String get repositoryFolder => p.dirname(p.absolute(trackerDirectory));

  String get reinstallCommand => './$scriptName';

  Future<bool> hasInstallScript() {
    return File(p.join(repositoryFolder, scriptName)).exists();
  }
}
