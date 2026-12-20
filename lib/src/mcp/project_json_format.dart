import '../domain/dto/entities/feature_map_entity.dart';
import '../domain/dto/entities/harness_tree_entity.dart';
import '../domain/dto/entities/library_feature_entity.dart';
import '../domain/dto/entities/tracked_project_entity.dart';

/// How the MCP tools show projects, layers and packages to an agent.
class ProjectJsonFormat {
  const ProjectJsonFormat();

  Map<String, Object?> treeJson(HarnessTreeEntity tree) {
    return {
      'setups': [
        for (final node in tree.setups)
          {
            'id': node.setup.id,
            'template': node.setup.templateDirectory,
            'claudeMd': node.setup.claudeMdPath,
            'groups': [
              for (final groupNode in node.groups)
                {
                  'id': groupNode.group.id,
                  'claudeMd': groupNode.group.claudeMdPath,
                  'projects': [
                    for (final project in groupNode.projects)
                      projectJson(project),
                  ],
                },
            ],
            'projects': [
              for (final project in node.projects) projectJson(project),
            ],
          },
      ],
      'projectsWithoutSetup': [
        for (final project in tree.unassignedProjects) projectJson(project),
      ],
    };
  }

  Map<String, Object?> projectJson(TrackedProjectEntity project) {
    return {
      'name': project.name,
      'path': project.path,
      'claudeMd': '${project.path}/CLAUDE.md',
    };
  }

  Map<String, Object?> featureMapJson(FeatureMapEntity featureMap) {
    return {
      'libraries': [
        for (final library in featureMap.libraries)
          {
            ...projectJson(library.project),
            'packages': [
              for (final feature in library.features) featureJson(feature),
            ],
          },
      ],
    };
  }

  Map<String, Object?> featureJson(LibraryFeatureEntity feature) {
    return {
      'name': feature.name,
      'version': feature.version,
      'description': feature.description,
      'directory': feature.directory,
      'usedBy': feature.usedBy,
    };
  }
}
