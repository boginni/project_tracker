import 'package:feature_mcp/feature_mcp.dart';

import '../../domain/dto/entities/feature_map_entity.dart';
import '../../domain/dto/entities/harness_tree_entity.dart';
import '../../domain/repositories/feature_repository.dart';
import '../../domain/repositories/harness_layer_repository.dart';
import '../project_json_format.dart';

class GetProjectToolController extends McpToolController {
  const GetProjectToolController(
    this.layerRepository,
    this.featureRepository, {
    required this.jsonFormat,
  });

  final HarnessLayerRepository layerRepository;

  final FeatureRepository featureRepository;

  final ProjectJsonFormat jsonFormat;

  @override
  String get name => 'get_project';

  @override
  String get description =>
      'One tracked project: its folder, the setup and group its CLAUDE.md comes from, the '
      'shared packages it uses and, for a library, the packages it ships.';

  @override
  Map<String, Object?> get inputSchema {
    return const {
      'type': 'object',
      'properties': {
        'name': {
          'type': 'string',
          'description': 'The project’s name, as list_projects gives it.',
        },
      },
      'required': ['name'],
    };
  }

  @override
  Future<McpToolResultEntity> call(Map<String, Object?> arguments) async {
    final projectName = requiredText(arguments, 'name');
    final treeResult = await layerRepository.getTree();
    final featuresResult = await featureRepository.getFeatureMap();

    if (treeResult.isFailure) {
      throw McpToolException(
        'Could not read the projects: ${treeResult.failure}',
      );
    }

    if (featuresResult.isFailure) {
      throw McpToolException(
        'Could not read the packages: ${featuresResult.failure}',
      );
    }

    return McpToolResultEntity.json(
      _projectJson(projectName, treeResult.success, featuresResult.success),
    );
  }

  Map<String, Object?> _projectJson(
    String projectName,
    HarnessTreeEntity tree,
    FeatureMapEntity featureMap,
  ) {
    for (final setupNode in tree.setups) {
      for (final project in setupNode.projects) {
        if (project.name == projectName) {
          return {
            ...jsonFormat.projectJson(project),
            'setup': setupNode.setup.id,
            ..._packagesJson(projectName, featureMap),
          };
        }
      }

      for (final groupNode in setupNode.groups) {
        for (final project in groupNode.projects) {
          if (project.name == projectName) {
            return {
              ...jsonFormat.projectJson(project),
              'setup': setupNode.setup.id,
              'group': groupNode.group.id,
              'groupClaudeMd': groupNode.group.claudeMdPath,
              ..._packagesJson(projectName, featureMap),
            };
          }
        }
      }
    }

    for (final project in tree.unassignedProjects) {
      if (project.name == projectName) {
        return {
          ...jsonFormat.projectJson(project),
          ..._packagesJson(projectName, featureMap),
        };
      }
    }

    throw McpToolException(
      'No tracked project is named "$projectName"; list_projects gives their names.',
    );
  }

  Map<String, Object?> _packagesJson(
    String projectName,
    FeatureMapEntity featureMap,
  ) {
    return {
      'usesPackages': [
        for (final feature in featureMap.features)
          if (feature.usedBy.contains(projectName)) feature.key,
      ],
      'shipsPackages': [
        for (final library in featureMap.libraries)
          if (library.project.name == projectName)
            for (final feature in library.features)
              jsonFormat.featureJson(feature),
      ],
    };
  }
}
