import '../enums/developer_context_enum.dart';
import 'workspace_project_entity.dart';

class WorkspaceEntity {
  final String id;
  final String name;
  final String directory;
  final List<WorkspaceProjectEntity> projects;
  final DeveloperContextEnum developerContext;
  final DateTime? createdAt;

  const WorkspaceEntity({
    required this.id,
    required this.name,
    required this.directory,
    this.projects = const [],
    this.developerContext = DeveloperContextEnum.full,
    this.createdAt,
  });

  String get goalsPath => '$directory/GOALS.md';

  String get constraintsPath => '$directory/CONSTRAINTS.md';

  WorkspaceProjectEntity? projectNamed(String name) =>
      projects.where((project) => project.name == name).firstOrNull;
}
