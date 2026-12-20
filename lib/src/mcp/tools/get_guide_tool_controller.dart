import 'package:feature_mcp/feature_mcp.dart';

import '../agent_guide_text.dart';

class GetGuideToolController extends McpToolController {
  const GetGuideToolController();

  @override
  String get name => 'get_guide';

  @override
  String get description =>
      'How the user’s projects share their harness (CLAUDE.md layers) and their packages '
      '(libraries used by path), and the rules for using or changing a shared package. Read '
      'it before writing something reusable or touching a shared package.';

  @override
  Future<McpToolResultEntity> call(Map<String, Object?> arguments) async {
    return const McpToolResultEntity(agentGuideText);
  }
}
