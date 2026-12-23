import 'package:feature_mcp/feature_mcp.dart';
import 'package:path/path.dart' as p;

import 'agent_guide_text.dart';

/// This app's MCP server, the same in its program and in its settings page.
class ProjectTrackerMcpSettingsFactory {
  const ProjectTrackerMcpSettingsFactory();

  /// [trackerDirectory] is absolute: the program runs from whichever project the agent works in.
  McpServerSettingsEntity build({required String trackerDirectory}) {
    return McpServerSettingsEntity(
      serverName: 'project-tracker',
      programName: 'project_tracker_mcp',
      projectFolder: p.dirname(trackerDirectory),
      dataFolder: p.join(trackerDirectory, 'mcp'),
      programArguments: ['--tracker', trackerDirectory],
      defaultInstructions: agentInstructionsText,
      defaultGuide: agentGuideText,
      guideToolDescription:
          'How the user’s projects share their harness (CLAUDE.md layers) and their packages '
          '(libraries used by path), and the rules for using or changing a shared package. Read '
          'it before writing something reusable or touching a shared package.',
    );
  }
}
