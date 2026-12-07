import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_rule_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/refactor_need_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/rule_overview_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/rule_refactor_target_entity.dart';
import 'package:project_tracker/src/domain/repositories/rule_repository.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/ui/rule_detail/controllers/rule_detail_controller.dart';
import 'package:project_tracker/src/ui/rule_detail/controllers/rule_detail_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockRuleRepository extends Mock implements RuleRepository {}

class _MockTrackerWatchRepository extends Mock
    implements TrackerWatchRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

const _rule = HarnessRuleEntity(
  id: '0001-enum-suffix',
  title: 'Enums end with Enum',
  statement: '',
  interpretation: 'Every enum type name ends with Enum.',
);

RuleRefactorTargetEntity _target(String name) => RuleRefactorTargetEntity(
  name: name,
  directory: '/p/$name',
  reportFilePath: '/t/rules/0001-enum-suffix/reports/$name.json',
  refactor: const RefactorNeedEntity(
    summary: '3 enums lack the suffix.',
    affectedFiles: 3,
    examples: [],
    suggestion: 'Rename them.',
  ),
);

void main() {
  late StreamController<Result<void>> changes;
  late _MockTrackerWatchRepository watchRepository;
  late RuleDetailStore store;
  late RuleDetailController controller;
  late _MockTerminalController terminalController;

  setUp(() {
    changes = StreamController<Result<void>>.broadcast();
    watchRepository = _MockTrackerWatchRepository();
    when(watchRepository.watchChanges).thenAnswer((_) => changes.stream);
    store = RuleDetailStore();
    terminalController = _MockTerminalController();
    when(
      () => terminalController.openClaude(
        title: any(named: 'title'),
        workingDirectory: any(named: 'workingDirectory'),
        prompt: any(named: 'prompt'),
      ),
    ).thenAnswer((_) async {});
    controller = RuleDetailController(
      _MockRuleRepository(),
      watchRepository,
      id: '0001-x',
      store: store,
      terminalController: terminalController,
    );
  });

  tearDown(() => changes.close());

  test(
    'given watching twice when starting then the store keeps one subscription',
    () {
      controller.startWatchingChanges();
      final subscription = store.changesSubscription;
      controller.startWatchingChanges();

      expect(subscription, isNotNull);
      expect(store.changesSubscription, same(subscription));
      verify(watchRepository.watchChanges).called(1);
    },
  );

  test(
    'given a subscription when stopping then the store no longer holds it',
    () {
      controller.startWatchingChanges();
      controller.stopWatchingChanges();

      expect(store.changesSubscription, isNull);
      expect(changes.hasListener, isFalse);
    },
  );

  test(
    'given two of three targets selected when starting agents then one agent opens per selected project and the selection clears',
    () async {
      store.state = RuleDetailStoreState.success(
        RuleOverviewEntity(
          rule: _rule,
          reports: const [],
          pendingProjects: const [],
          refactorTargets: [_target('a'), _target('b'), _target('c')],
        ),
      );
      controller
        ..toggleTarget('a')
        ..toggleTarget('c');

      await controller.startAgents(title: 'Claude');

      final directories = verify(
        () => terminalController.openClaude(
          title: any(named: 'title'),
          workingDirectory: captureAny(named: 'workingDirectory'),
          prompt: any(named: 'prompt'),
        ),
      ).captured;
      expect(directories, ['/p/a', '/p/c']);
      expect(store.selection, isEmpty);
    },
  );

  test(
    'given everything selected when toggling all then nothing is selected',
    () {
      store.state = RuleDetailStoreState.success(
        RuleOverviewEntity(
          rule: _rule,
          reports: const [],
          pendingProjects: const [],
          refactorTargets: [_target('a'), _target('b')],
        ),
      );

      controller.toggleAllTargets();
      expect(store.selection, {'a', 'b'});

      controller.toggleAllTargets();
      expect(store.selection, isEmpty);
    },
  );

  test(
    'given a target when building the prompt then it names the rule and the report to update',
    () {
      final prompt = RuleDetailController.refactorPrompt(_rule, _target('a'));

      expect(prompt, contains('0001-enum-suffix'));
      expect(prompt, contains('Every enum type name ends with Enum.'));
      expect(prompt, contains('/t/rules/0001-enum-suffix/reports/a.json'));
      expect(prompt, contains('Never commit'));
    },
  );
}
