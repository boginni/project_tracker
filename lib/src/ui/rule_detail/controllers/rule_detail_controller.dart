import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/rule_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import 'rule_detail_store.dart';

class RuleDetailController {
  final RuleRepository repository;
  final TrackerWatchRepository watchRepository;
  final String? id;
  final RuleDetailStore store;

  const RuleDetailController(
    this.repository,
    this.watchRepository, {
    required this.id,
    required this.store,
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
}
