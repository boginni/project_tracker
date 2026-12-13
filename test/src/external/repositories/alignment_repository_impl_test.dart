import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/enums/alignment_result_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/alignment_verdict_enum.dart';
import 'package:project_tracker/src/domain/dto/params/start_alignment_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/alignment_datasource.dart';
import 'package:project_tracker/src/external/datasources/agent_session_datasource.dart';
import 'package:project_tracker/src/external/datasources/alignment_detail_datasource.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_history_datasource.dart';
import 'package:project_tracker/src/external/datasources/principle_detail_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/alignment_repository_impl.dart';
import 'package:project_tracker/src/external/repositories/principle_repository_impl.dart';

class _MockHistory extends Mock implements HarnessHistoryDatasource {}

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}

void main() {
  late Directory root;
  late String tracker;
  late AlignmentRepositoryImpl repository;

  void write(String relative, Object json) {
    File(p.join(tracker, relative))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(json is String ? json : jsonEncode(json));
  }

  setUp(() {
    root = Directory.systemTemp.createTempSync('alignment_test');
    tracker = p.join(root.path, 'tracker');
    final history = _MockHistory();
    when(history.head).thenAnswer((_) async => 'abc123');
    repository = AlignmentRepositoryImpl(
      TrackerDatasource(tracker),
      AlignmentDatasource(tracker),
      history,
      AgentSessionDatasource('$tracker/claude'),
      AlignmentDetailDatasource(
        TrackerDatasource(tracker),
        AlignmentDatasource(tracker),
        AgentSessionDatasource('$tracker/claude'),
        const _InlineIsolateDatasource(),
      ),
    );
    write('setups/app_template/setup.json', {
      'id': 'app_template',
      'template': '/p/app_template',
      'createdAt': '2026-12-01T00:00:00.000',
    });
    write('setups/super_app/setup.json', {
      'id': 'super_app',
      'template': '/p/super_app',
      'createdAt': '2026-12-02T00:00:00.000',
    });
    write('principles/0001-a/principle.json', {
      'title': 'A',
      'status': 'active',
      'importance': 40,
    });
    write('principles/0002-b/principle.json', {
      'title': 'B',
      'status': 'active',
      'importance': 90,
    });
    write('principles/0003-c/principle.json', {
      'title': 'C',
      'status': 'inactive',
    });
    write('alignments/PROCEDURE.md', '# Procedure');
  });

  tearDown(() => root.deleteSync(recursive: true));

  test(
    'given no setup chosen when planning then the oldest setup is tested against the active principles, most important first, the agent is pointed at the run file instead of a list of principles, and nothing is written',
    () async {
      final plan = (await repository.planAlignment(
        const StartAlignmentParamsEntity(setupId: null),
      )).success;

      final run = plan.detail.run;
      expect(run.id, startsWith('0001-app_template-'));
      expect(run.claudeMdPath, '/p/app_template/CLAUDE.md');
      expect(run.principleIds, ['0002-b', '0001-a']);
      expect(plan.setups.map((setup) => setup.id), [
        'app_template',
        'super_app',
      ]);
      expect(plan.detail.procedure, '# Procedure');
      expect(plan.detail.agent.filesToldToRead, [
        p.join(tracker, 'alignments', 'PROCEDURE.md'),
        '/p/app_template/CLAUDE.md',
        p.join(tracker, 'alignments', run.id, 'alignment.json'),
      ]);
      expect(
        plan.detail.agent.prompt,
        allOf(
          contains(p.join(tracker, 'alignments', run.id, 'alignment.json')),
          contains(
            p.join(tracker, 'alignments', run.id, 'results', '<id>.json'),
          ),
          isNot(contains('0002-b')),
        ),
      );
      expect(
        Directory(
          p.join(tracker, 'alignments'),
        ).listSync().whereType<Directory>(),
        isEmpty,
      );
    },
  );

  test(
    'given a setup when starting then the run and a requested result per principle are written',
    () async {
      final detail = (await repository.startAlignment(
        const StartAlignmentParamsEntity(setupId: 'super_app'),
      )).success;

      expect(detail.run.setupId, 'super_app');
      expect(detail.run.version, 'abc123');
      expect(
        detail.entries.map((entry) => entry.result?.status),
        everyElement(AlignmentResultStatusEnum.requested),
      );
      expect(detail.pending, 2);
    },
  );

  test(
    'given finished results when loading the catalog then each principle carries its latest verdict',
    () async {
      final detail = (await repository.startAlignment(
        const StartAlignmentParamsEntity(setupId: null),
      )).success;
      write('alignments/${detail.run.id}/results/0002-b.json', {
        'status': 'done',
        'verdict': 'weak',
        'evidence': ['quote', 3],
      });
      write('alignments/${detail.run.id}/results/0001-a.json', {
        'status': 'done',
        'verdict': 'nonsense',
      });

      final reloaded = (await repository.getAlignment(detail.run.id)).success;
      expect(reloaded.countOf(AlignmentVerdictEnum.weak), 1);
      expect(reloaded.entries.first.result?.evidence, ['quote']);

      final catalog = (await PrincipleRepositoryImpl(
        TrackerDatasource(tracker),
        PrincipleDetailDatasource(
          TrackerDatasource(tracker),
          AlignmentDatasource(tracker),
          const _InlineIsolateDatasource(),
        ),
      ).getPrinciples()).success;
      expect(catalog.alignment?.verdicts, {
        '0002-b': AlignmentVerdictEnum.weak,
      });
    },
  );

  test('given no active principle when planning then it fails', () async {
    for (final id in ['0001-a', '0002-b']) {
      write('principles/$id/principle.json', {'status': 'inactive'});
    }

    final result = await repository.planAlignment(
      const StartAlignmentParamsEntity(setupId: null),
    );

    expect(result.failure, isA<NoActivePrinciplesFailure>());
  });
}
