import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/harness_rule_entity.dart';
import '../../../domain/dto/entities/rule_refactor_target_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/rule_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'rule_detail_store.dart';

class RuleDetailController {
  final RuleRepository repository;
  final TrackerWatchRepository watchRepository;
  final String? id;
  final RuleDetailStore store;
  final TerminalController terminalController;

  const RuleDetailController(
    this.repository,
    this.watchRepository, {
    required this.id,
    required this.store,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is RuleDetailStoreInitialState) {
      store.state = RuleDetailStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = RuleDetailStoreState.loading();
    await refresh();
  }

  void startWatchingChanges() {
    store.changesSubscription ??= watchRepository.watchChanges().listen(
      onChanges,
    );
  }

  void stopWatchingChanges() {
    unawaited(store.changesSubscription?.cancel());
    store.changesSubscription = null;
  }

  void onChanges(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }

    unawaited(refresh());
  }

  Future<void> refresh() async {
    final id = this.id;

    if (id == null || id.isEmpty) {
      final failure = RuleNotFoundFailure('', StackTrace.current);
      store.state = RuleDetailStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getRuleOverview(id);

    if (result.isFailure) {
      store.state = RuleDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = RuleDetailStoreState.success(result.success);
  }

  void toggleTarget(String name) {
    final selection = {...store.selection};

    if (!selection.remove(name)) {
      selection.add(name);
    }

    store.selection = selection;
  }

  void toggleAllTargets() {
    if (store.state case RuleDetailStoreSuccessState(:final overview)) {
      final names = {
        for (final target in overview.refactorTargets) target.name,
      };

      store.selection = store.selection.containsAll(names) ? {} : names;
    }
  }

  Future<void> startAgents({required String title}) async {
    if (store.state case RuleDetailStoreSuccessState(:final overview)) {
      final selection = store.selection;
      store.selection = {};

      for (final target in overview.refactorTargets) {
        if (selection.contains(target.name)) {
          await terminalController.openClaude(
            title: '${target.name.replaceFirst('@', '')} · $title',
            workingDirectory: target.directory,
            prompt: refactorPrompt(overview.rule, target),
          );
        }
      }
    }
  }

  static String refactorPrompt(
    HarnessRuleEntity rule,
    RuleRefactorTargetEntity target,
  ) {
    final refactor = target.refactor;

    return 'Refactor this code to follow the harness rule ${rule.id} '
        '("${rule.title}"): ${rule.interpretation} The rule is already in '
        "this project's harness; this is the code change only. Its report "
        '(${target.reportFilePath}) counted ${refactor.affectedFiles} files: '
        '${refactor.summary} Suggestion: ${refactor.suggestion} Find every '
        'case yourself (the count may be stale), follow this '
        "project's CLAUDE.md, and verify with the analyzer and the tests. "
        'Then update that report: remove "refactor" (or set its "needed" to '
        'false if anything is left, with what), add one line to "summary" '
        'about the refactor, and set "updatedAt" to now. Change nothing else '
        'in the report. Never commit.';
  }
}
