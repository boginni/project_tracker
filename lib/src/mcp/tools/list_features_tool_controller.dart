import 'package:feature_mcp/feature_mcp.dart';

import '../../domain/repositories/feature_repository.dart';
import '../project_json_format.dart';

class ListFeaturesToolController extends McpToolController {
  const ListFeaturesToolController(
    this.featureRepository, {
    required this.jsonFormat,
  });

  final FeatureRepository featureRepository;

  final ProjectJsonFormat jsonFormat;

  @override
  String get name => 'list_features';

  @override
  String get description =>
      'Every library of shared packages (feature_lib, feature_support_lib, music_lib…): each '
      'package with its version, description, folder and the projects using it by path. Look '
      'here before writing something reusable.';

  @override
  Future<McpToolResultEntity> call(Map<String, Object?> arguments) async {
    final result = await featureRepository.getFeatureMap();

    if (result.isFailure) {
      throw McpToolException('Could not read the packages: ${result.failure}');
    }

    return McpToolResultEntity.json(jsonFormat.featureMapJson(result.success));
  }
}
