import '../../../domain/dto/entities/harness_proposal_entity.dart';
import '../../../domain/dto/entities/proposal_project_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';
import '../../../domain/dto/params/request_fixes_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/proposal_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'proposal_detail_store.dart';

class ProposalDetailController {
  final ProposalRepository repository;
  final DesktopRepository desktopRepository;
  final String? id;
  final ProposalDetailStore store;
  final TerminalController terminalController;

  const ProposalDetailController(
    this.repository,
    this.desktopRepository, {
    required this.id,
    required this.store,
    required this.terminalController,
  });

  static const pendingFixesFile = 'docs/harness/pending-fixes.md';

  Future<void> init() async {
    if (store.state is ProposalDetailStoreInitialState) {
      store.state = ProposalDetailStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = ProposalDetailStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final id = this.id;

    if (id == null || id.isEmpty) {
      final failure = ProposalNotFoundFailure('', StackTrace.current);
      store.state = ProposalDetailStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getProposalDetail(id);

    if (result.isFailure) {
      store.state = ProposalDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = ProposalDetailStoreState.success(result.success);
  }

  void toggleProject(String name) {
    final selection = {...store.selection};

    if (selection.remove(name) == null) {
      selection[name] = FixModeEnum.harness;
    }

    store.selection = selection;
  }

  void setMode(String name, FixModeEnum mode) {
    store.selection = {...store.selection, name: mode};
  }

  Future<void> openDocument() async {
    if (store.state case ProposalDetailStoreSuccessState(:final detail)) {
      final result = await desktopRepository.openFile(
        detail.proposal.documentPath,
      );

      if (result.isFailure) {
        result.failure.throwError();
      }
    }
  }

  Future<void> askClaudeToApplyToLayer({required String title}) async {
    if (store.state case ProposalDetailStoreSuccessState(:final detail)) {
      final proposal = detail.proposal;

      await terminalController.openClaude(
        title: '${proposal.id} · $title',
        prompt:
            'Apply the harness change proposal ${proposal.id} '
            '(${proposal.documentPath}) to its layer only (the setup '
            "template's or the group's CLAUDE.md, per its scope in "
            'proposal.json; ask me if the scope is unclear). Read it fully: '
            'it says what to change and why. Projects get it separately, '
            "from the app's per-project fixes. When done, set its status to "
            'applied as tracker/README.md describes. Never commit.',
      );
    }
  }

  Future<void> startAgents({required String title}) async {
    final selection = store.selection;
    final id = this.id;

    if (selection.isEmpty || id == null) {
      return;
    }

    final result = await repository.requestFixes(
      RequestFixesParamsEntity(proposalId: id, modeByProject: selection),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    final detail = result.success;
    store.selection = {};
    store.state = ProposalDetailStoreState.success(detail);

    for (final entry in detail.projects) {
      if (selection[entry.project.name] case final mode?) {
        await terminalController.openClaude(
          title: '${entry.project.name} · $title',
          workingDirectory: entry.project.path,
          prompt: fixPrompt(detail.proposal, entry, mode),
        );
      }
    }
  }

  static String fixPrompt(
    HarnessProposalEntity proposal,
    ProposalProjectEntity entry,
    FixModeEnum mode,
  ) {
    final name = entry.project.name;
    final harness =
        'Harness fix from proposal ${proposal.id}. Read '
        '${proposal.documentPath} fully: before, after and why. Update this '
        "project's harness (CLAUDE.md and what it points to) so it says what "
        "the proposal's After says, adapted to this project's language, "
        'structure and examples; keep what is specific to this project, and '
        'fix anything there that contradicts it.';
    final code = switch (mode) {
      FixModeEnum.harness =>
        'Do not change code. Find the code that does not follow the new rule '
            'and record it in $pendingFixesFile (create it if missing) under '
            'a section for ${proposal.id}: the affected files, what to change '
            'and the suggested refactor, so this project knows it benefits '
            'from the fix.',
      FixModeEnum.refactor =>
        'Then refactor the code that does not follow it, following this '
            "project's CLAUDE.md, and verify with the analyzer and the tests. "
            'Record anything you leave undone in $pendingFixesFile under a '
            'section for ${proposal.id}.',
    };
    final report =
        'Finally overwrite ${entry.fixFilePath} with JSON: {"project": '
        '"$name", "mode": "${mode.name}", "status": "done" or "failed", '
        '"summary": "<what changed, what is left>", "updatedAt": "<ISO 8601 '
        'now>"}. Never commit.';

    return '$harness $code $report';
  }
}
