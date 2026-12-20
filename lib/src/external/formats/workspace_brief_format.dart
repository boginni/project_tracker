import 'package:path/path.dart' as p;

import '../../domain/dto/entities/agent_brief_entity.dart';
import '../../domain/dto/entities/workspace_agent_entity.dart';
import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/entities/workspace_story_entity.dart';
import '../../domain/dto/entities/workspace_task_entity.dart';
import '../../domain/dto/enums/developer_context_enum.dart';
import '../../domain/dto/enums/workspace_role_enum.dart';

/// The single place that writes what each workspace agent gets.
class WorkspaceBriefFormat {
  final WorkspaceEntity workspace;
  final WorkspaceStoryEntity story;
  final String Function(WorkspaceRoleEnum role) procedurePath;

  const WorkspaceBriefFormat({
    required this.workspace,
    required this.story,
    required this.procedurePath,
  });

  static const _unattended =
      'You run unattended: a program started you, nobody reads your messages '
      'or answers questions, so never stop to ask. What you need from the '
      'user goes in the file the procedure names.';

  String get _projectLines => [
    for (final project in workspace.projects)
      '- ${project.name}: ${project.path}',
  ].join('\n');

  WorkspaceAgentEntity productOwner({
    String? sessionId,
    String? resumeSessionId,
    String message = '',
  }) {
    final procedure = procedurePath(WorkspaceRoleEnum.productOwner);

    return WorkspaceAgentEntity(
      role: WorkspaceRoleEnum.productOwner,
      name: '${workspace.name} · PO · ${story.title}',
      resumeSessionId: resumeSessionId,
      brief: AgentBriefEntity(
        workingDirectory: workspace.directory,
        addDirectories: [
          for (final project in workspace.projects) project.path,
        ],
        filesToldToRead: [
          procedure,
          workspace.goalsPath,
          workspace.constraintsPath,
          story.jsonPath,
        ],
        sessionId: sessionId,
        prompt:
            '${_opening(resumeSessionId, message)}You are the product owner '
            'of the ${workspace.name} workspace, refining the story '
            '"${story.title}" (${story.jsonPath}). $_unattended Follow '
            '$procedure exactly. Write ${story.storyPath}, then set "stage" '
            'to "story_review" in ${story.jsonPath}. Read the projects; change '
            'none of them.\nProjects:\n$_projectLines',
      ),
    );
  }

  WorkspaceAgentEntity techLead({
    String? sessionId,
    String? resumeSessionId,
    String message = '',
  }) {
    final procedure = procedurePath(WorkspaceRoleEnum.techLead);

    return WorkspaceAgentEntity(
      role: WorkspaceRoleEnum.techLead,
      name: '${workspace.name} · Tech lead · ${story.title}',
      resumeSessionId: resumeSessionId,
      brief: AgentBriefEntity(
        workingDirectory: workspace.directory,
        addDirectories: [
          for (final project in workspace.projects) project.path,
        ],
        filesToldToRead: [
          procedure,
          workspace.goalsPath,
          workspace.constraintsPath,
          story.storyPath,
        ],
        sessionId: sessionId,
        prompt:
            '${_opening(resumeSessionId, message)}You are the tech lead of '
            'the ${workspace.name} workspace, planning the approved story '
            '"${story.title}" (${story.storyPath}). $_unattended Follow '
            '$procedure exactly. Write ${story.planPath} and one task file '
            'per task in ${story.tasksDirectory}, then set "stage" to '
            '"plan_review" in ${story.jsonPath}. Read the projects; change '
            'none of them.\nProjects:\n$_projectLines',
      ),
    );
  }

  WorkspaceAgentEntity developer(
    WorkspaceTaskEntity task, {
    String? sessionId,
    String? resumeSessionId,
    String message = '',
  }) {
    final procedure = procedurePath(WorkspaceRoleEnum.developer);
    final path = workspace.projectNamed(task.project)?.path ?? '';
    final isFull = workspace.developerContext == DeveloperContextEnum.full;

    return WorkspaceAgentEntity(
      role: WorkspaceRoleEnum.developer,
      name: '${workspace.name} · ${task.project} · ${task.title}',
      resumeSessionId: resumeSessionId,
      brief: AgentBriefEntity(
        workingDirectory: path,
        addDirectories: [
          if (isFull) workspace.directory else story.tasksDirectory,
        ],
        filesLoadedAtStart: [p.join(path, 'CLAUDE.md')],
        filesToldToRead: [
          procedure,
          task.filePath,
          if (isFull) ...[
            workspace.goalsPath,
            workspace.constraintsPath,
            story.storyPath,
            story.planPath,
          ],
        ],
        sessionId: sessionId,
        prompt:
            '${_opening(resumeSessionId, message)}You are the developer of '
            'the task ${task.id} in the project ${task.project} ($path). '
            '$_unattended Follow $procedure exactly. Your instructions are in '
            '${task.filePath}. Change only this project and, in that file, '
            'only "status", "summary", "howToTest" and "needs".'
            '${isFull ? ' The story is ${story.storyPath} and the plan '
                      '${story.planPath}; the workspace goals and constraints '
                      'are ${workspace.goalsPath} and '
                      '${workspace.constraintsPath}.' : ''}'
            ' Never commit.',
      ),
    );
  }

  static String _opening(String? resumeSessionId, String message) {
    if (resumeSessionId == null) {
      return '';
    }

    return message.trim().isEmpty
        ? 'You stopped before finishing. Go on from where you were.\n\n'
        : 'The user answered:\n\n${message.trim()}\n\nTake it into account '
              'and go on, following the same instructions:\n\n';
  }
}
