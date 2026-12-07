import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_rule_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_setup_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/refactor_need_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/rule_report_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/rule_report_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/rule_scope_kind_enum.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/rule_repository_impl.dart';

class MockTrackerDatasource extends Mock implements TrackerDatasource {}

void main() {
  late MockTrackerDatasource tracker;
  late RuleRepositoryImpl repository;

  const rule = HarnessRuleEntity(
    id: '0001-enum-suffix',
    title: 'Enum files end with _enum',
    statement: 'when using enums, file name ends with _enum',
    interpretation: '',
  );

  RuleReportEntity report(String project) => RuleReportEntity(
    ruleId: rule.id,
    projectName: project,
    status: RuleReportStatusEnum.applied,
    summary: '',
    changes: const [],
  );

  setUp(() {
    tracker = MockTrackerDatasource();
    repository = RuleRepositoryImpl(tracker);

    when(() => tracker.getGroups()).thenAnswer((_) async => []);
    when(() => tracker.getSetups()).thenAnswer(
      (_) async => const [
        HarnessSetupEntity(
          id: 'app_template',
          name: 'app_template',
          templateDirectory: '/p/app_template',
        ),
      ],
    );
    when(
      () => tracker.reportFilePath(any(), any()),
    ).thenAnswer(
      (invocation) => '/t/${invocation.positionalArguments[1]}.json',
    );

    when(() => tracker.getProjects()).thenAnswer(
      (_) async => const [
        TrackedProjectEntity(name: 'music_lib', path: '/p/music_lib'),
        TrackedProjectEntity(name: 'violin_app', path: '/p/violin_app'),
      ],
    );
  });

  test(
    'given a report for an untracked project when loading then it is ignored',
    () async {
      when(() => tracker.getRule(rule.id)).thenAnswer((_) async => rule);
      when(() => tracker.getReports(rule.id)).thenAnswer(
        (_) async => [report('music_lib'), report('removed_app')],
      );

      final result = await repository.getRuleOverview(rule.id);

      expect(result.success.reports.map((r) => r.projectName), ['music_lib']);
      expect(result.success.pendingProjects.map((p) => p.name), ['violin_app']);
    },
  );

  test(
    'given an unknown id when loading then it fails with rule not found',
    () async {
      when(() => tracker.getRule('nope')).thenAnswer((_) async => null);

      final result = await repository.getRuleOverview('nope');

      expect(result.failure, isA<RuleNotFoundFailure>());
    },
  );

  test(
    'given several rules when listing then the newest comes first',
    () async {
      when(() => tracker.getRules()).thenAnswer(
        (_) async => const [
          rule,
          HarnessRuleEntity(
            id: '0002-b',
            title: 'B',
            statement: '',
            interpretation: '',
          ),
        ],
      );
      when(() => tracker.getReports(any())).thenAnswer((_) async => []);

      final result = await repository.getRuleOverviews();

      expect(result.success.map((o) => o.rule.id), ['0002-b', rule.id]);
    },
  );

  test(
    'given a setup rule and a layer report when loading then the layer is listed apart and only setup projects are pending',
    () async {
      const scoped = HarnessRuleEntity(
        id: '0003-x',
        title: 'X',
        statement: '',
        interpretation: '',
        scopeKind: RuleScopeKindEnum.setup,
        scopeId: 'app_template',
      );
      when(() => tracker.getProjects()).thenAnswer(
        (_) async => const [
          TrackedProjectEntity(
            name: 'music_lib',
            path: '/p/m',
            setupId: 'app_template',
          ),
          TrackedProjectEntity(
            name: 'other',
            path: '/p/o',
            setupId: 'super_app_template',
          ),
        ],
      );
      when(() => tracker.getRule(scoped.id)).thenAnswer((_) async => scoped);
      when(() => tracker.getReports(scoped.id)).thenAnswer(
        (_) async => [
          RuleReportEntity(
            ruleId: scoped.id,
            projectName: '@setup.app_template',
            status: RuleReportStatusEnum.applied,
            summary: '',
            changes: const [],
          ),
        ],
      );

      final result = await repository.getRuleOverview(scoped.id);

      expect(
        result.success.layerReports.single.projectName,
        '@setup.app_template',
      );
      expect(result.success.reports, isEmpty);
      expect(result.success.pendingProjects.map((p) => p.name), ['music_lib']);
    },
  );

  test(
    'given refactors in a project and a setup when loading then both are targets in their folders',
    () async {
      const refactor = RefactorNeedEntity(
        summary: '',
        affectedFiles: 2,
        examples: [],
        suggestion: '',
      );
      when(() => tracker.getRule(rule.id)).thenAnswer((_) async => rule);
      when(() => tracker.getReports(rule.id)).thenAnswer(
        (_) async => [
          report('music_lib'),
          RuleReportEntity(
            ruleId: rule.id,
            projectName: 'violin_app',
            status: RuleReportStatusEnum.applied,
            summary: '',
            changes: const [],
            refactor: refactor,
          ),
          RuleReportEntity(
            ruleId: rule.id,
            projectName: '@setup.app_template',
            status: RuleReportStatusEnum.applied,
            summary: '',
            changes: const [],
            refactor: refactor,
          ),
        ],
      );

      final result = await repository.getRuleOverview(rule.id);

      expect(
        result.success.refactorTargets.map((t) => (t.name, t.directory)),
        [
          ('@setup.app_template', '/p/app_template'),
          ('violin_app', '/p/violin_app'),
        ],
      );
      expect(
        result.success.refactorTargets.last.reportFilePath,
        '/t/violin_app.json',
      );
    },
  );
}
