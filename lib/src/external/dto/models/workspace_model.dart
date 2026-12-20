import '../../../domain/dto/entities/workspace_entity.dart';
import '../../../domain/dto/entities/workspace_project_entity.dart';
import '../../../domain/dto/enums/developer_context_enum.dart';

class WorkspaceModel {
  const WorkspaceModel();

  WorkspaceEntity fromJson(
    Map<String, dynamic> json, {
    required String id,
    required String directory,
  }) {
    final projects = json['projects'];

    return WorkspaceEntity(
      id: id,
      name: json['name'] as String? ?? id,
      directory: directory,
      projects: [
        if (projects is List)
          for (final project in projects.whereType<Map<String, dynamic>>())
            if (project case {
              'name': final String name,
              'path': final String path,
            })
              WorkspaceProjectEntity(name: name, path: path),
      ],
      developerContext: json['developerContext'] == 'brief'
          ? DeveloperContextEnum.brief
          : DeveloperContextEnum.full,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }
}
