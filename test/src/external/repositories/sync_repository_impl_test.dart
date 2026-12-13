import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/entities/sync_target_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/agent_session_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/fix_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_report_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_target_kind_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/sync_verdict_enum.dart';
import 'package:project_tracker/src/domain/dto/params/request_sync_refactors_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/start_sync_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/dto/enums/claude_md_suggestion_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/sync_project_params_entity.dart';
import 'package:project_tracker/src/external/datasources/agent_session_datasource.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_history_datasource.dart';
import 'package:project_tracker/src/external/datasources/source_stats_datasource.dart';
import 'package:project_tracker/src/external/datasources/sync_detail_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/sync_repository_impl.dart';

class _MockHistory extends Mock implements HarnessHistoryDatasource {}

class _MockSourceStats extends Mock implements SourceStatsDatasource {}

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}

void main() {
  late Directory sandbox;
  late String tracker;
  late _MockSourceStats sourceStats;
  late SyncRepositoryImpl repository;

  void write(String relative, Object json) {
    File(p.join(tracker, relative))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(json));
  }

  Map<String, dynamic> read(String relative) =>
      jsonDecode(File(p.join(tracker, relative)).readAsStringSync())
          as Map<String, dynamic>;

  setUp(() {
    sandbox = Directory.systemTemp.createTempSync('sync_repository_test');
    tracker = p.join(sandbox.path, 'tracker');
    final history = _MockHistory();
    when(history.head).thenAnswer((_) async => 'abc123');
    sourceStats = _MockSourceStats();
    repository = SyncRepositoryImpl(
      TrackerDatasource(tracker),
      history,
      const HarnessDatasource(),
      AgentSessionDatasource('$tracker/claude'),
      SyncDetailDatasource(
        TrackerDatasource(tracker),
        sourceStats,
        AgentSessionDatasource('$tracker/claude'),
        const _InlineIsolateDatasource(),
      ),
    );

    write('projects.json', {
      'projects': [
        {'name': 'violin_app', 'path': '/p/violin_app', 'group': 'music'},
        {'name': 'music_lib', 'path': '/p/music_lib', 'group': 'music'},
        {
          'name': 'gamerpg',
          'path': p.join(sandbox.path, 'gamerpg'),
          'setup': 'app_template',
        },
      ],
    });
    write('groups/music/group.json', {
      'id': 'music',
      'name': 'music',
      'setup': 'app_template',
    });
    write('setups/app_template/setup.json', {
      'id': 'app_template',
      'name': 'app_template',
      'template': '/p/app_template',
    });
  });

  tearDown(() => sandbox.deleteSync(recursive: true));

  test(
    'given tracked projects when loading candidates then each carries its group and line count',
    () async {
      when(
        () => sourceStats.countSourceLines(any()),
      ).thenAnswer((invocation) async => 1000);

      final result = await repository.getCandidates();

      expect(result.success.map((c) => c.project.name), [
        'violin_app',
        'music_lib',
        'gamerpg',
      ]);
      expect(result.success.first.groupId, 'music');
      expect(result.success.last.groupId, isNull);
      expect(result.success.first.sourceLines, 1000);
    },
  );

  test(
    'given a selection when planning a sync then it shows the next id, the procedure and each agent without writing anything',
    () async {
      write('syncs/0004-audit-old/sync.json', {
        'id': '0004-audit-old',
        'mode': 'audit',
        'targets': <Object>[],
      });
      File(p.join(tracker, 'syncs', 'PROCEDURE.md')).writeAsStringSync(
        '# Procedure',
      );

      final result = await repository.planSync(
        const StartSyncParamsEntity(
          mode: SyncModeEnum.refactor,
          targets: [
            SyncTargetEntity(
              kind: SyncTargetKindEnum.group,
              id: 'music',
              projects: ['violin_app', 'music_lib'],
            ),
          ],
        ),
      );

      final plan = result.success;
      expect(plan.sync.id, startsWith('0005-refactor-'));
      expect(plan.procedure, '# Procedure');
      expect(plan.agents.single.workingDirectory, endsWith('groups/music'));
      expect(plan.agents.single.prompt, contains(plan.sync.id));
      expect(
        Directory(p.join(tracker, 'syncs')).listSync().map(
          (entity) => p.basename(entity.path),
        ),
        unorderedEquals(['0004-audit-old', 'PROCEDURE.md']),
      );
    },
  );

  test(
    'given a group and a project when starting a sync then it is numbered, versioned and every project is requested',
    () async {
      final result = await repository.startSync(
        const StartSyncParamsEntity(
          mode: SyncModeEnum.audit,
          targets: [
            SyncTargetEntity(
              kind: SyncTargetKindEnum.group,
              id: 'music',
              projects: ['violin_app', 'music_lib'],
            ),
            SyncTargetEntity(
              kind: SyncTargetKindEnum.project,
              id: 'gamerpg',
              projects: ['gamerpg'],
            ),
          ],
        ),
      );

      final detail = result.success;
      expect(detail.sync.id, startsWith('0001-audit-'));
      expect(detail.sync.version, 'abc123');
      expect(detail.projects.map((entry) => entry.project.name), [
        'violin_app',
        'music_lib',
        'gamerpg',
      ]);
      expect(
        detail.projects.map((entry) => entry.report?.status),
        everyElement(SyncReportStatusEnum.requested),
      );
      expect(detail.groupDirectories.keys, ['music']);
      expect(detail.procedurePath, endsWith('syncs/PROCEDURE.md'));
    },
  );

  test(
    'given a started sync when loading it then each agent has a saved session id and, while starting, counts as working',
    () async {
      final started = await repository.startSync(
        const StartSyncParamsEntity(
          mode: SyncModeEnum.audit,
          targets: [
            SyncTargetEntity(
              kind: SyncTargetKindEnum.project,
              id: 'violin_app',
              projects: ['violin_app'],
            ),
          ],
        ),
      );

      final agent = started.success.agents.single;
      expect(agent.sessionId, matches(RegExp('^[0-9a-f]{8}-[0-9a-f]{4}-4')));
      expect(agent.sessionStatus, AgentSessionStatusEnum.working);
      expect(
        started.success.projects.single.agentStatus,
        AgentSessionStatusEnum.working,
      );

      final saved = await repository.getSyncDetail(started.success.sync.id);
      expect(saved.success.sync.targets.single.sessionId, agent.sessionId);
    },
  );

  test(
    'given an old sync with no session recorded and a report still requested when loading it then the agent is not running',
    () async {
      write('syncs/0001-audit-old/sync.json', {
        'id': '0001-audit-old',
        'mode': 'audit',
        'createdAt': '2026-01-01T00:00:00.000',
        'targets': [
          {
            'kind': 'project',
            'id': 'violin_app',
            'projects': ['violin_app'],
          },
        ],
      });
      write('syncs/0001-audit-old/reports/violin_app.json', {
        'project': 'violin_app',
        'status': 'requested',
      });

      final detail = (await repository.getSyncDetail('0001-audit-old')).success;

      expect(
        detail.projects.single.agentStatus,
        AgentSessionStatusEnum.untracked,
      );
      expect(detail.stoppedCount, 1);
      expect(detail.runningCount, 0);
    },
  );

  test('given no projects when starting a sync then it fails', () async {
    final result = await repository.startSync(
      const StartSyncParamsEntity(mode: SyncModeEnum.audit, targets: []),
    );

    expect(result.failure, isA<EmptySyncFailure>());
    expect(Directory(p.join(tracker, 'syncs')).existsSync(), isFalse);
  });

  test(
    'given an untracked project when starting a sync then nothing is written',
    () async {
      final result = await repository.startSync(
        const StartSyncParamsEntity(
          mode: SyncModeEnum.refactor,
          targets: [
            SyncTargetEntity(
              kind: SyncTargetKindEnum.project,
              id: 'ghost',
              projects: ['ghost'],
            ),
          ],
        ),
      );

      expect(result.failure, isA<ProjectNotFoundFailure>());
      expect(Directory(p.join(tracker, 'syncs')).existsSync(), isFalse);
    },
  );

  test(
    'given finished reports when loading syncs then the newest comes first with its verdicts',
    () async {
      write('syncs/0001-audit-2026-12-01/sync.json', {
        'mode': 'audit',
        'targets': [
          {
            'kind': 'project',
            'id': 'gamerpg',
            'projects': ['gamerpg'],
          },
        ],
      });
      write('syncs/0002-refactor-2026-12-08/sync.json', {
        'mode': 'refactor',
        'targets': [
          {
            'kind': 'group',
            'id': 'music',
            'projects': ['violin_app', 'music_lib'],
          },
        ],
      });
      write('syncs/0002-refactor-2026-12-08/reports/violin_app.json', {
        'status': 'done',
        'verdict': 'out_of_line',
      });
      write('syncs/0002-refactor-2026-12-08/reports/music_lib.json', {
        'status': 'done',
        'verdict': 'in_line',
      });

      final result = await repository.getSyncs();

      expect(result.success.map((detail) => detail.sync.id), [
        '0002-refactor-2026-12-08',
        '0001-audit-2026-12-01',
      ]);
      final latest = result.success.first;
      expect(latest.sync.mode, SyncModeEnum.refactor);
      expect(latest.countOf(SyncVerdictEnum.outOfLine), 1);
      expect(latest.countOf(SyncVerdictEnum.inLine), 1);
    },
  );

  test(
    'given a report with a refactor when requesting refactors then only the refactor fields change',
    () async {
      write('syncs/0001-audit-2026-12-01/sync.json', {
        'mode': 'audit',
        'targets': [
          {
            'kind': 'project',
            'id': 'gamerpg',
            'projects': ['gamerpg'],
          },
        ],
      });
      write('syncs/0001-audit-2026-12-01/reports/gamerpg.json', {
        'status': 'done',
        'verdict': 'drifting',
        'summary': 'kept',
        'refactor': {'needed': true, 'summary': 's', 'affectedFiles': 2},
      });

      final result = await repository.requestRefactors(
        const RequestSyncRefactorsParamsEntity(
          syncId: '0001-audit-2026-12-01',
          projects: ['gamerpg'],
        ),
      );

      final report = result.success.projects.single.report;
      expect(report?.refactorStatus, FixStatusEnum.requested);
      expect(report?.needsRefactor, isTrue);
      final json = read('syncs/0001-audit-2026-12-01/reports/gamerpg.json');
      expect(json['summary'], 'kept');
      expect(json['refactorStatus'], 'requested');
    },
  );

  test(
    'given a suggested CLAUDE.md when applying it then the project file is replaced and the project is marked synced',
    () async {
      final projectClaudeMd = File(p.join(sandbox.path, 'gamerpg', 'CLAUDE.md'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('# Old');
      write('syncs/0001-audit-2026-12-01/sync.json', {
        'mode': 'audit',
        'version': 'v1',
        'targets': [
          {
            'kind': 'project',
            'id': 'gamerpg',
            'projects': ['gamerpg'],
          },
        ],
      });
      write('syncs/0001-audit-2026-12-01/reports/gamerpg.json', {
        'status': 'done',
        'claudeMdSummary': 'Adds the store rule.',
      });
      File(
          p.join(tracker, 'syncs/0001-audit-2026-12-01/claude_md/gamerpg.md'),
        )
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('# New');

      final loaded = await repository.getSyncDetail('0001-audit-2026-12-01');
      final suggestion = loaded.success.projects.single.claudeMdSuggestion;
      expect(suggestion?.current, '# Old');
      expect(suggestion?.suggested, '# New');
      expect(suggestion?.summary, 'Adds the store rule.');
      expect(suggestion?.status, ClaudeMdSuggestionStatusEnum.pending);

      final result = await repository.applyClaudeMdSuggestion(
        const SyncProjectParamsEntity(
          syncId: '0001-audit-2026-12-01',
          project: 'gamerpg',
        ),
      );

      expect(projectClaudeMd.readAsStringSync(), '# New');
      expect(
        result.success.projects.single.claudeMdSuggestion?.status,
        ClaudeMdSuggestionStatusEnum.applied,
      );
      final projects = read('projects.json')['projects'] as List<dynamic>;
      expect(
        projects.cast<Map<String, dynamic>>().last['harnessVersion'],
        'v1',
      );
    },
  );

  test(
    'given a suggested CLAUDE.md when discarding it then the project file is untouched',
    () async {
      final projectClaudeMd = File(p.join(sandbox.path, 'gamerpg', 'CLAUDE.md'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('# Old');
      write('syncs/0001-audit-2026-12-01/sync.json', {
        'mode': 'audit',
        'targets': [
          {
            'kind': 'project',
            'id': 'gamerpg',
            'projects': ['gamerpg'],
          },
        ],
      });
      write('syncs/0001-audit-2026-12-01/reports/gamerpg.json', {
        'status': 'done',
      });
      File(
          p.join(tracker, 'syncs/0001-audit-2026-12-01/claude_md/gamerpg.md'),
        )
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('# New');

      final result = await repository.discardClaudeMdSuggestion(
        const SyncProjectParamsEntity(
          syncId: '0001-audit-2026-12-01',
          project: 'gamerpg',
        ),
      );

      expect(projectClaudeMd.readAsStringSync(), '# Old');
      expect(
        result.success.projects.single.claudeMdSuggestion?.status,
        ClaudeMdSuggestionStatusEnum.discarded,
      );
    },
  );
}
