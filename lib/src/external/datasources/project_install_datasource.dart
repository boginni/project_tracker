import 'dart:io';

import 'package:path/path.dart' as p;

class ProjectInstallDatasource {
  const ProjectInstallDatasource(
    this.defaultScriptPath, {
    this.ownScriptPaths = const [
      'install.sh',
      'install_linux.sh',
      'scripts/install.sh',
      'scripts/install_linux.sh',
      'tool/install.sh',
    ],
  });

  final String defaultScriptPath;

  final List<String> ownScriptPaths;

  /// Returns the first of [ownScriptPaths] that [projectPath] has.
  Future<String?> findOwnScript(String projectPath) async {
    for (final relativePath in ownScriptPaths) {
      if (await File(p.join(projectPath, relativePath)).exists()) {
        return relativePath;
      }
    }

    return null;
  }

  Future<bool> isFlutterLinuxApp(String projectPath) async {
    final hasLinuxRunner = await File(
      p.join(projectPath, 'linux', 'CMakeLists.txt'),
    ).exists();
    final hasPubspec = await File(p.join(projectPath, 'pubspec.yaml')).exists();

    return hasLinuxRunner && hasPubspec;
  }

  Future<bool> hasDefaultScript() => File(defaultScriptPath).exists();
}
