import '../../../domain/repositories/rule_repository.dart';
import 'rules_store.dart';

class RulesController {
  final RuleRepository repository;
  final RulesStore store;

  const RulesController(
    this.repository, {
    required this.store,
  });

  Future<void> init() async {
    if (store.state is RulesStoreInitialState) {
      store.state = RulesStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = RulesStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getRuleOverviews();

    if (result.isFailure) {
      store.state = RulesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    if (result.success.isEmpty) {
      store.state = RulesStoreState.empty();
      return;
    }

    store.state = RulesStoreState.success(result.success);
  }
}
