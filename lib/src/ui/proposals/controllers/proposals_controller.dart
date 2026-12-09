import '../../../domain/dto/params/add_proposal_params_entity.dart';
import '../../../domain/dto/params/write_proposal_params_entity.dart';
import '../../../domain/repositories/proposal_repository.dart';
import 'add_proposal_store.dart';
import 'proposals_store.dart';
import 'write_proposal_store.dart';

class ProposalsController {
  final ProposalRepository repository;
  final ProposalsStore store;
  final AddProposalStore addProposalStore;
  final WriteProposalStore writeProposalStore;

  const ProposalsController(
    this.repository, {
    required this.store,
    required this.addProposalStore,
    required this.writeProposalStore,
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

  void startWriting() {
    writeProposalStore.titleController.clear();
    writeProposalStore.isSubmitting = false;
    writeProposalStore.failure = null;
    writeProposalStore.writtenProposalId = null;
  }

  Future<void> writeProposal() async {
    if (!(writeProposalStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    writeProposalStore.isSubmitting = true;
    writeProposalStore.failure = null;

    final result = await repository.writeProposal(
      WriteProposalParamsEntity(
        title: writeProposalStore.titleController.text,
      ),
    );

    if (result.isFailure) {
      writeProposalStore.isSubmitting = false;
      writeProposalStore.failure = result.failure;
      result.failure.throwError();
    }

    writeProposalStore.isSubmitting = false;
    writeProposalStore.writtenProposalId = result.success.id;
    await refresh();
  }

  void startAdding() {
    addProposalStore.pathController.clear();
    addProposalStore.isSubmitting = false;
    addProposalStore.failure = null;
    addProposalStore.addedProposalId = null;
  }

  Future<void> addProposal() async {
    if (!(addProposalStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    addProposalStore.isSubmitting = true;
    addProposalStore.failure = null;

    final result = await repository.addProposal(
      AddProposalParamsEntity(
        documentPath: addProposalStore.pathController.text,
      ),
    );

    if (result.isFailure) {
      addProposalStore.isSubmitting = false;
      addProposalStore.failure = result.failure;
      result.failure.throwError();
    }

    addProposalStore.isSubmitting = false;
    addProposalStore.addedProposalId = result.success.id;
    await refresh();
  }
}
