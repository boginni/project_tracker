import '../../../domain/dto/params/add_proposal_params_entity.dart';
import '../../../domain/repositories/proposal_repository.dart';
import 'add_proposal_store.dart';
import 'proposals_store.dart';

class ProposalsController {
  final ProposalRepository repository;
  final ProposalsStore store;
  final AddProposalStore addProposalStore;

  const ProposalsController(
    this.repository, {
    required this.store,
    required this.addProposalStore,
  });

  Future<void> init() async {
    if (store.state is ProposalsStoreInitialState) {
      store.state = ProposalsStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = ProposalsStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getProposals();

    if (result.isFailure) {
      store.state = ProposalsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = result.success.isEmpty
        ? ProposalsStoreState.empty()
        : ProposalsStoreState.success(result.success);
  }

  void startAdding() {
    addProposalStore.pathController.clear();
    addProposalStore.state = AddProposalStoreState.idle();
  }

  Future<void> addProposal() async {
    if (!(addProposalStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    addProposalStore.state = AddProposalStoreState.submitting();

    final result = await repository.addProposal(
      AddProposalParamsEntity(
        documentPath: addProposalStore.pathController.text,
      ),
    );

    if (result.isFailure) {
      addProposalStore.state = AddProposalStoreState.failure(result.failure);
      result.failure.throwError();
    }

    addProposalStore.state = AddProposalStoreState.added(result.success.id);
    await refresh();
  }
}
