import 'dart:io';

import 'package:path/path.dart' as p;

/// QUIRK: install scripts depend on the platform, Linux or macOS.
class ProjectInstallDatasource {
  const ProjectInstallDatasource(
    this.toolFolder, {
    this.ownScriptPaths = const [
      'install.sh',
      'scripts/install.sh',
      'tool/install.sh',
    ],
  });

  final String toolFolder;

  final List<String> ownScriptPaths;

  String get platformName => Platform.isMacOS ? 'macos' : 'linux';

  String get defaultScriptPath =>
      p.join(toolFolder, 'install_${platformName}_app.sh');

  /// Returns the first of the platform's own scripts that [projectPath] has.
  Future<String?> findOwnScript(String projectPath) async {
    final platformScriptPaths = [
      'install_$platformName.sh',
      'scripts/install_$platformName.sh',
    ];

    for (final relativePath in [...platformScriptPaths, ...ownScriptPaths]) {
      if (await File(p.join(projectPath, relativePath)).exists()) {
        return relativePath;
      }
    }

    return null;
  }

  Future<bool> isFlutterDesktopApp(String projectPath) async {
    final runnerFile = Platform.isMacOS
        ? p.join(projectPath, 'macos', 'Runner.xcodeproj', 'project.pbxproj')
        : p.join(projectPath, 'linux', 'CMakeLists.txt');
    final hasRunner = await File(runnerFile).exists();
    final hasPubspec = await File(p.join(projectPath, 'pubspec.yaml')).exists();

    return hasRunner && hasPubspec;
  }

  Future<bool> hasDefaultScript() => File(defaultScriptPath).exists();
}
