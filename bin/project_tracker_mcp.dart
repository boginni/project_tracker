import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:project_tracker/src/mcp/mcp_dependencies.dart';

const _usage = '''
The MCP server agents use to learn the user's projects, harness layers and shared packages.

  project_tracker_mcp --tracker /absolute/path/to/project_tracker/tracker

TRACKER_DIRECTORY in the environment works too. See README.md ("MCP server").
''';

Future<void> main(List<String> args) async {
  final trackerFlag = args.indexOf('--tracker');
  final trackerDirectory = trackerFlag >= 0 && trackerFlag + 1 < args.length
      ? args[trackerFlag + 1]
      : Platform.environment['TRACKER_DIRECTORY'] ?? '';

  if (trackerDirectory.isEmpty) {
    stderr.write(_usage);
    exit(64);
  }

  await McpDependencies(
    trackerDirectory: p.normalize(p.absolute(trackerDirectory)),
  ).buildServer().run();
}
