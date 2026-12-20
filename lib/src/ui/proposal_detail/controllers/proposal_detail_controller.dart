import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/harness_proposal_entity.dart';
import '../../../domain/dto/entities/proposal_detail_entity.dart';
import '../../../domain/dto/entities/proposal_project_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';
import '../../../domain/dto/enums/proposal_status_enum.dart';
import '../../../domain/dto/params/request_fixes_params_entity.dart';
import '../../../domain/dto/params/save_proposal_document_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/proposal_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'proposal_detail_store.dart';

const pendingFixesFile = 'docs/harness/pending-fixes.md';

class ProposalDetailController {
  final ProposalRepository repository;
  final DesktopRepository desktopRepository;
  final TrackerWatchRepository watchRepository;
  final String? id;
  final ProposalDetailStore store;
  final TerminalController terminalController;

  const ProposalDetailController(
    this.repository,
    this.desktopRepository,
    this.watchRepository, {
    required this.id,
    required this.store,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is ProposalDetailStoreInitialState) {
      store.state = ProposalDetailStoreState.loading();
      await refresh();

      if (store.state case ProposalDetailStoreSuccessState(:final detail)) {
        store.isEditing = detail.proposal.status == ProposalStatusEnum.draft;
      }
    }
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

    _showDetail(result.success);
  }

  void _showDetail(ProposalDetailEntity detail) {
    final document = detail.proposal.document;
    final hasUnsavedChanges =
        store.loadedDocument != null &&
        store.documentController.text != store.loadedDocument;

    if (hasUnsavedChanges == false &&
        store.documentController.text != document) {
      store.documentController.text = document;
    }

    store.loadedDocument = document;
    store.state = ProposalDetailStoreState.success(detail);
  }

  void toggleEditing() {
    store.isEditing = !store.isEditing;
  }

  void discardEdits() {
    store.documentController.text = store.loadedDocument ?? '';
  }

  Future<void> saveDocument() async {
    final id = this.id;

    if (id == null || store.documentController.text == store.loadedDocument) {
      return;
    }

    store.isSaving = true;

    final result = await repository.saveDocument(
      SaveProposalDocumentParamsEntity(
        id: id,
        document: store.documentController.text,
      ),
    );

    store.isSaving = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.loadedDocument = result.success.document;
    await refresh();
  }

  Future<void> markReady() async {
    final id = this.id;

    if (id == null) {
      return;
    }

    await saveDocument();

    final result = await repository.markReady(id);

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.isEditing = false;
    await refresh();
  }

  Future<void> refineWithClaude({required String title}) async {
    await saveDocument();

    if (store.state case ProposalDetailStoreSuccessState(:final detail)) {
      await terminalController.openChat(
        title: '${detail.proposal.id} · $title',
        prompt: refinePrompt(detail),
      );
    }
  }

  static String refinePrompt(ProposalDetailEntity detail) {
    final proposal = detail.proposal;

    return 'Refine the draft harness change proposal ${proposal.id} '
        '(${proposal.documentPath}), following the harness-proposal skill. '
        'In short: read the draft, the shape a finished proposal must have '
        '(${detail.templatePath}), the main harness in its scope and the '
        "latest proposals' style. First tell me whether the idea holds: does "
        'the harness already say it, or the opposite? Then find real examples '
        'in the tracked projects (code that breaks it and code that follows '
        'it, with paths), and rewrite the document to the template, keeping '
        'my words where they are precise. Update proposal.json (title, scope) '
        'but leave its status as draft. Do not change any harness. Never '
        'commit.';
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
    _showDetail(detail);

    for (final proposalProject in detail.projects) {
      if (selection[proposalProject.project.name] case final mode?) {
        await terminalController.openClaude(
          title: '${proposalProject.project.name} · $title',
          workingDirectory: proposalProject.project.path,
          prompt: fixPrompt(detail.proposal, proposalProject, mode),
        );
      }
    }
  }

  static String fixPrompt(
    HarnessProposalEntity proposal,
    ProposalProjectEntity proposalProject,
    FixModeEnum mode,
  ) {
    final name = proposalProject.project.name;
    final harness =
        'Harness fix from proposal ${proposal.id}. Read '
        '${proposal.documentPath} fully: before, after and why. Update this '
        "project's harness (CLAUDE.md and what it points to) so it says what "
        "the proposal's After says, adapted to this project's language, "
        'structure and examples; keep what is specific to this project, and '
        'fix anything there that contradicts it. The CLAUDE.md stands alone: '
        'never mention the proposal, a template or the tracker. If this '
        'project deliberately does otherwise and the right call is not '
        'obvious, keep its text and say so in the summary.';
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
        'Finally overwrite ${proposalProject.fixFilePath} with JSON: {"project": '
        '"$name", "mode": "${mode.name}", "status": "done" or "failed", '
        '"summary": "<what changed, what is left>", "updatedAt": "<ISO 8601 '
        'now>"}. Never commit.';

    return '$harness $code $report';
  }
}
