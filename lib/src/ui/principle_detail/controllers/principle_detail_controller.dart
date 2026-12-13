import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/entities/principle_detail_entity.dart';
import '../../../domain/dto/enums/principle_status_enum.dart';
import '../../../domain/dto/params/save_principle_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/principle_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'improve_writing_store.dart';
import 'principle_detail_store.dart';

class PrincipleDetailController {
  final PrincipleRepository repository;
  final TrackerWatchRepository watchRepository;
  final String? id;
  final PrincipleDetailStore store;
  final ImproveWritingStore improveWritingStore;
  final TerminalController terminalController;

  const PrincipleDetailController(
    this.repository,
    this.watchRepository, {
    required this.id,
    required this.store,
    required this.improveWritingStore,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is PrincipleDetailStoreInitialState) {
      store.state = PrincipleDetailStoreState.loading();
      await refresh();

      if (store.state case PrincipleDetailStoreSuccessState(
        :final detail,
      ) when _isBlank(detail.principle)) {
        startEditing();
      }
    }
  }

  Future<void> retry() async {
    store.state = PrincipleDetailStoreState.loading();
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

    if (store.state is! PrincipleDetailStoreEmptyState) {
      unawaited(refresh());
    }
  }

  Future<void> refresh() async {
    final id = this.id;

    if (id == null || id.isEmpty) {
      final failure = PrincipleNotFoundFailure('', StackTrace.current);

      store.state = PrincipleDetailStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getPrinciple(id);

    if (result.isFailure) {
      store.state = PrincipleDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    _showDetail(result.success);
  }

  void _showDetail(PrincipleDetailEntity detail) {
    if (store.state case PrincipleDetailStoreSuccessState(
      detail: final shownDetail,
    ) when shownDetail == detail) {
      return;
    }

    store.importance = detail.principle.importance.toDouble();
    store.state = PrincipleDetailStoreState.success(detail);
  }

  Future<void> startImprovingWriting() async {
    final id = this.id;

    improveWritingStore
      ..brief = null
      ..failure = null
      ..isStarted = false
      ..isRulesExpanded = false;

    if (id == null) {
      return;
    }

    improveWritingStore.isLoading = true;

    final result = await repository.planWritingImprovement(id);

    improveWritingStore.isLoading = false;

    if (result.isFailure) {
      improveWritingStore.failure = result.failure;
      result.failure.throwError();
    }

    improveWritingStore.brief = result.success;
  }

  void toggleWritingRules() {
    improveWritingStore.isRulesExpanded = !improveWritingStore.isRulesExpanded;
  }

  Future<void> startWritingAgent({required String title}) async {
    final brief = improveWritingStore.brief;

    if (brief == null) {
      return;
    }

    improveWritingStore.isStarted = true;
    await terminalController.openClaude(
      title: title,
      workingDirectory: brief.agent.workingDirectory,
      addDirectories: brief.agent.addDirectories,
      prompt: brief.agent.prompt,
    );
  }

  Future<void> applySuggestion() async {
    final id = this.id;

    if (id == null) {
      return;
    }

    final result = await repository.applySuggestion(id);

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showDetail(result.success);
  }

  Future<void> discardSuggestion() async {
    final id = this.id;

    if (id == null) {
      return;
    }

    final result = await repository.discardSuggestion(id);

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showDetail(result.success);
  }

  void startEditing() {
    if (store.state case PrincipleDetailStoreSuccessState(:final detail)) {
      final principle = detail.principle;

      store.titleController.text = principle.title;
      store.statementController.text = principle.statement;
      store.explanationController.text = principle.explanation;
      store.implementationController.text = principle.implementation;
      store.exceptionsController.text = principle.exceptions;
      store.status = principle.status;
      store.groupId = detail.group?.id;
      store.isEditing = true;
    }
  }

  void cancelEditing() {
    store.isEditing = false;
  }

  void setStatus(PrincipleStatusEnum status) {
    store.status = status;
  }

  void setGroup(String? groupId) {
    store.groupId = groupId;
  }

  void dragImportance(double importance) {
    store.importance = importance;
  }

  Future<void> saveImportance(double importance) async {
    store.importance = importance;

    if (store.state case PrincipleDetailStoreSuccessState(:final detail)) {
      await _savePrinciple(
        _paramsOf(detail.principle, importance: importance.round()),
      );
    }
  }

  Future<void> save() async {
    final id = this.id;

    if (id == null || !(store.formKey.currentState?.validate() ?? false)) {
      return;
    }

    await _savePrinciple(
      SavePrincipleParamsEntity(
        id: id,
        title: store.titleController.text,
        statement: store.statementController.text,
        explanation: store.explanationController.text,
        implementation: store.implementationController.text,
        exceptions: store.exceptionsController.text,
        status: store.status,
        groupId: store.groupId,
        importance: store.importance.round(),
      ),
    );
    store.isEditing = false;
  }

  Future<void> toggleStatus() async {
    if (store.state case PrincipleDetailStoreSuccessState(:final detail)) {
      final principle = detail.principle;

      await _savePrinciple(
        _paramsOf(
          principle,
          status: switch (principle.status) {
            PrincipleStatusEnum.active => PrincipleStatusEnum.inactive,
            PrincipleStatusEnum.inactive => PrincipleStatusEnum.active,
          },
        ),
      );
    }
  }

  Future<void> delete() async {
    final id = this.id;

    if (id == null) {
      return;
    }

    final result = await repository.deletePrinciple(id);

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.isEditing = false;
    store.state = PrincipleDetailStoreState.empty();
  }

  Future<void> _savePrinciple(SavePrincipleParamsEntity params) async {
    store.isSaving = true;

    final result = await repository.savePrinciple(params);

    store.isSaving = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    _showDetail(result.success);
  }

  static SavePrincipleParamsEntity _paramsOf(
    HarnessPrincipleEntity principle, {
    PrincipleStatusEnum? status,
    int? importance,
  }) => SavePrincipleParamsEntity(
    id: principle.id,
    title: principle.title,
    statement: principle.statement,
    explanation: principle.explanation,
    implementation: principle.implementation,
    exceptions: principle.exceptions,
    status: status ?? principle.status,
    groupId: principle.groupId,
    importance: importance ?? principle.importance,
  );

  static bool _isBlank(HarnessPrincipleEntity principle) =>
      principle.statement.isEmpty &&
      principle.explanation.isEmpty &&
      principle.implementation.isEmpty;
}
