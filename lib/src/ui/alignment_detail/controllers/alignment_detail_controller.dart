import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/alignment_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import 'alignment_detail_store.dart';

class AlignmentDetailController {
  final AlignmentRepository repository;
  final TrackerWatchRepository watchRepository;
  final String? id;
  final AlignmentDetailStore store;

  const AlignmentDetailController(
    this.repository,
    this.watchRepository, {
    required this.id,
    required this.store,
  });

  Future<void> init() async {
    if (store.state is AlignmentDetailStoreInitialState) {
      store.state = AlignmentDetailStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = AlignmentDetailStoreState.loading();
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
      final failure = AlignmentNotFoundFailure('', StackTrace.current);

      store.state = AlignmentDetailStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getAlignment(id);

    if (result.isFailure) {
      store.state = AlignmentDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = AlignmentDetailStoreState.success(result.success);
  }

  void togglePrinciple(String principleId) {
    final expanded = {...store.expandedPrinciples};

    if (expanded.remove(principleId) == false) {
      expanded.add(principleId);
    }

    store.expandedPrinciples = expanded;
  }

  void toggleAgent() {
    store.isAgentExpanded = !store.isAgentExpanded;
  }

  void toggleProcedure() {
    store.isProcedureExpanded = !store.isProcedureExpanded;
  }
}
