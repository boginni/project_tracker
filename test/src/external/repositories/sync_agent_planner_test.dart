import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_project_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_run_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/sync_target_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_target_kind_enum.dart';
import 'package:project_tracker/src/external/repositories/sync_agent_planner.dart';

SyncProjectEntity _entry(String name) => SyncProjectEntity(
  project: TrackedProjectEntity(name: name, path: '/p/$name'),
  reportFilePath: '/t/syncs/0001-audit-x/reports/$name.json',
);

SyncAgentPlanner _planner(List<SyncTargetEntity> targets) => SyncAgentPlanner(
  sync: SyncRunEntity(
    id: '0001-audit-x',
    mode: SyncModeEnum.audit,
    targets: targets,
  ),
  projects: [_entry('violin_app'), _entry('music_lib'), _entry('gamerpg')],
  procedurePath: '/t/syncs/PROCEDURE.md',
  groupDirectories: const {'music': '/t/groups/music'},
);

void main() {
  test(
    'given a project target when planning then the agent starts in the project, loads its CLAUDE.md and is told to follow the procedure unattended',
    () {
      final agent = _planner(const [
        SyncTargetEntity(
          kind: SyncTargetKindEnum.project,
          id: 'gamerpg',
          projects: ['gamerpg'],
        ),
      ]).plan().single;

      expect(agent.workingDirectory, '/p/gamerpg');
      expect(agent.addDirectories, isEmpty);
      expect(agent.filesLoadedAtStart, ['/p/gamerpg/CLAUDE.md']);
      expect(agent.filesToldToRead, ['/t/syncs/PROCEDURE.md']);
      expect(agent.prompt, contains('Harness sync 0001-audit-x'));
      expect(agent.prompt, contains('never stop to ask'));
      expect(
        agent.prompt,
        contains(
          'gamerpg (/p/gamerpg): report /t/syncs/0001-audit-x/reports/gamerpg.json',
        ),
      );
      expect(agent.prompt, contains('change nothing but the report'));
      expect(agent.prompt, contains('Never commit'));
    },
  );

  test(
    'given a group target when planning then the agent starts in the group folder, attaches members and reads each member CLAUDE.md as its guide',
    () {
      final agent = _planner(const [
        SyncTargetEntity(
          kind: SyncTargetKindEnum.group,
          id: 'music',
          projects: ['violin_app', 'music_lib'],
        ),
      ]).plan().single;

      expect(agent.workingDirectory, '/t/groups/music');
      expect(agent.addDirectories, ['/p/violin_app', '/p/music_lib']);
      expect(agent.filesLoadedAtStart, ['/t/groups/music/CLAUDE.md']);
      expect(agent.filesToldToRead, [
        '/t/syncs/PROCEDURE.md',
        '/p/violin_app/CLAUDE.md',
        '/p/music_lib/CLAUDE.md',
      ]);
      expect(agent.prompt, contains('is not a guide here'));
      expect(agent.prompt, contains('judge it by that alone'));
      expect(agent.prompt, isNot(contains('app_template')));
    },
  );
}
