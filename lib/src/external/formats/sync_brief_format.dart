import 'package:path/path.dart' as p;

import '../../domain/dto/entities/sync_agent_entity.dart';
import '../../domain/dto/entities/sync_project_entity.dart';
import '../../domain/dto/entities/sync_run_entity.dart';
import '../../domain/dto/entities/sync_target_entity.dart';
import '../../domain/dto/enums/agent_session_status_enum.dart';
import '../../domain/dto/enums/sync_mode_enum.dart';
import '../../domain/dto/enums/sync_target_kind_enum.dart';

class SyncBriefFormat {
  final SyncRunEntity sync;
  final List<SyncProjectEntity> projects;
  final String procedurePath;
  final Map<String, String> groupDirectories;
  final Map<String, AgentSessionStatusEnum> sessionStatuses;

  const SyncBriefFormat({
    required this.sync,
    required this.projects,
    required this.procedurePath,
    required this.groupDirectories,
    this.sessionStatuses = const {},
  });

  List<SyncAgentEntity> agents() => [
    for (final target in sync.targets) ?_agentFor(target),
  ];

  SyncAgentEntity? _agentFor(SyncTargetEntity target) {
    final entries = projects
        .where(
          (syncProject) => target.projects.contains(syncProject.project.name),
        )
        .toList();

    if (entries.isEmpty) {
      return null;
    }

    switch (target.kind) {
      case SyncTargetKindEnum.project:
        final path = entries.single.project.path;

        return SyncAgentEntity(
          target: target,
          workingDirectory: path,
          filesLoadedAtStart: [p.join(path, 'CLAUDE.md')],
          filesToldToRead: [procedurePath, ...entries.single.baseFiles],
          prompt: _promptFor(entries, groupId: null),
          sessionStatus: sessionStatuses[target.id],
        );
      case SyncTargetKindEnum.group:
        final groupDirectory = groupDirectories[target.id] ?? '';

        return SyncAgentEntity(
          target: target,
          workingDirectory: groupDirectory,
          addDirectories: [
            for (final syncProject in entries) syncProject.project.path,
          ],
          filesLoadedAtStart: [p.join(groupDirectory, 'CLAUDE.md')],
          filesToldToRead: {
            procedurePath,

            for (final syncProject in entries) ...[
              p.join(syncProject.project.path, 'CLAUDE.md'),
              ...syncProject.baseFiles,
            ],
          }.toList(),
          prompt: _promptFor(entries, groupId: target.id),
          sessionStatus: sessionStatuses[target.id],
        );
    }
  }

  String _promptFor(
    List<SyncProjectEntity> entries, {
    required String? groupId,
  }) {
    final who = groupId == null
        ? 'this project'
        : 'the ${entries.length} projects of the $groupId group below, one '
              'after the other, in one session';
    final projectLines = [
      for (final syncProject in entries) _projectLine(syncProject),
    ].join('\n');
    final mode = switch (sync.mode) {
      SyncModeEnum.audit =>
        'Mode audit: check and report; change nothing but the report '
            'and suggested CLAUDE.md files.',
      SyncModeEnum.refactor =>
        'Mode refactor: check and fix in one pass, as the procedure says; '
            'leave the changes uncommitted.',
    };

    final group = groupId == null
        ? ''
        : '\nYou started in the group folder: its CLAUDE.md is about group '
              'sessions and is not a guide here. Before judging each project, '
              'read its own CLAUDE.md and what it points to, and judge it by '
              "that alone, never by a sibling's or by the group's. When "
              'several members break their own guides the same way, say so in '
              'one line of their summaries.';

    return 'Harness sync ${sync.id} for $who. You run unattended: a program '
        'started you, nobody reads your messages or answers questions, so '
        'never stop to ask. Follow $procedurePath exactly; the report file '
        'is your only output.\n$projectLines\n$mode$group\nNever commit.';
  }

  static String _projectLine(SyncProjectEntity syncProject) {
    final base = syncProject.baseFiles.isEmpty
        ? 'none'
        : syncProject.baseFiles.join(', ');

    return '- ${syncProject.project.name} (${syncProject.project.path}): report '
        '${syncProject.reportFilePath}; suggested CLAUDE.md '
        '${syncProject.claudeMdSuggestionPath}; base $base';
  }
}
