import 'package:feature_mcp/feature_mcp.dart';

import '../../domain/repositories/harness_layer_repository.dart';
import '../project_json_format.dart';

class ListProjectsToolController extends McpToolController {
  const ListProjectsToolController(
    this.layerRepository, {
    required this.jsonFormat,
  });

  final HarnessLayerRepository layerRepository;

  final ProjectJsonFormat jsonFormat;

  @override
  String get name => 'list_projects';

  @override
  String get description =>
      'Every tracked project, nested under its setup and group (the harness layers its '
      'CLAUDE.md comes from), with its folder and CLAUDE.md path.';

  @override
  Future<McpToolResultEntity> call(Map<String, Object?> arguments) async {
    final result = await layerRepository.getTree();

    if (result.isFailure) {
      throw McpToolException('Could not read the projects: ${result.failure}');
    }

    return McpToolResultEntity.json(jsonFormat.treeJson(result.success));
  }
}
