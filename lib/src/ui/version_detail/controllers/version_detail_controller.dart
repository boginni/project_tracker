import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/tracked_project_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/harness_history_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'version_detail_store.dart';

class VersionDetailController {
  final HarnessHistoryRepository repository;
  final String? hash;
  final VersionDetailStore store;
  final TerminalController terminalController;

  const VersionDetailController(
    this.repository, {
    required this.hash,
    required this.store,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is VersionDetailStoreInitialState) {
      store.state = VersionDetailStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = VersionDetailStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final hash = this.hash;

    if (hash == null || hash.isEmpty) {
      final failure = VersionNotFoundFailure('', StackTrace.current);

      store.state = VersionDetailStoreState.failure(failure);
      failure.throwError();
    }

    final Result(:isFailure, :failure, :success) = await repository.getVersion(
      hash,
    );

    if (isFailure) {
      store.state = VersionDetailStoreState.failure(failure);
      failure.throwError();
    }

    store.state = VersionDetailStoreState.success(success);
  }

  Future<void> applyToBehindProjects({required String title}) async {
    if (store.state case VersionDetailStoreSuccessState(:final detail)) {
      final version = detail.version;
      final names = [
        for (final affected in detail.behindProjects) affected.project.name,
      ];

      await terminalController.openClaude(
        title: '${version.shortHash} · $title',
        prompt:
            'Apply harness version ${version.shortHash} '
            '("${version.message}") to the projects that are behind it: '
            '${names.join(', ')}. Use the harness-sync skill. See the change '
            'with: git -C ${detail.historyDirectory} show ${version.hash}',
      );
    }
  }

  Future<void> askRefactor(
    TrackedProjectEntity project, {
    required String title,
  }) async {
    if (store.state case VersionDetailStoreSuccessState(:final detail)) {
      final version = detail.version;

      await terminalController.openClaude(
        title: '${project.name} · $title',
        workingDirectory: project.path,
        prompt:
            'Harness version ${version.shortHash} ("${version.message}") '
            "changed this project's harness rules. See the change with: git -C "
            '${detail.historyDirectory} show ${version.hash}. Find the code in '
            'this project that does not follow the changed rules and list it '
            "first; then refactor it following this project's CLAUDE.md and "
            'verify with the analyzer and the tests.',
      );
    }
  }
}
