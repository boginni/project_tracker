import '../../../domain/dto/entities/principle_group_entity.dart';
import '../../../domain/dto/params/create_principle_params_entity.dart';
import '../../../domain/dto/params/save_principle_group_params_entity.dart';
import '../../../domain/dto/params/start_alignment_params_entity.dart';
import '../../../domain/repositories/alignment_repository.dart';
import '../../../domain/repositories/principle_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'check_alignment_store.dart';
import 'new_principle_store.dart';
import 'principle_group_store.dart';
import 'principles_store.dart';

class PrinciplesController {
  final PrincipleRepository repository;
  final AlignmentRepository alignmentRepository;
  final PrinciplesStore store;
  final CheckAlignmentStore checkAlignmentStore;
  final TerminalController terminalController;
  final NewPrincipleStore newPrincipleStore;
  final PrincipleGroupStore groupStore;

  const PrinciplesController(
    this.repository,
    this.alignmentRepository, {
    required this.store,
    required this.checkAlignmentStore,
    required this.terminalController,
    required this.newPrincipleStore,
    required this.groupStore,
  });

  Future<void> init() async {
    if (store.state is PrinciplesStoreInitialState) {
      store.state = PrinciplesStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = PrinciplesStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getPrinciples();

    if (result.isFailure) {
      store.state = PrinciplesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    if (result.success.isEmpty) {
      store.state = PrinciplesStoreState.empty();
      return;
    }

    if (store.state case PrinciplesStoreSuccessState(
      :final catalog,
    ) when catalog == result.success) {
      return;
    }

    store.state = PrinciplesStoreState.success(result.success);
  }

  Future<void> startCheckingAlignment() async {
    checkAlignmentStore
      ..plan = null
      ..failure = null
      ..startedId = null
      ..isStarting = false
      ..isProcedureExpanded = false;
    await _planAlignment(null);
  }

  Future<void> selectAlignmentSetup(String setupId) => _planAlignment(setupId);

  Future<void> _planAlignment(String? setupId) async {
    checkAlignmentStore.isLoading = true;

    final result = await alignmentRepository.planAlignment(
      StartAlignmentParamsEntity(setupId: setupId),
    );

    checkAlignmentStore.isLoading = false;

    if (result.isFailure) {
      checkAlignmentStore.failure = result.failure;
      result.failure.throwError();
    }

    checkAlignmentStore.plan = result.success;
  }

  void toggleAlignmentProcedure() {
    checkAlignmentStore.isProcedureExpanded =
        !checkAlignmentStore.isProcedureExpanded;
  }

  Future<void> startAlignment({required String title}) async {
    final plan = checkAlignmentStore.plan;

    if (plan == null) {
      return;
    }

    checkAlignmentStore.isStarting = true;

    final result = await alignmentRepository.startAlignment(
      StartAlignmentParamsEntity(setupId: plan.detail.run.setupId),
    );

    checkAlignmentStore.isStarting = false;

    if (result.isFailure) {
      checkAlignmentStore.failure = result.failure;
      result.failure.throwError();
    }

    final agent = result.success.agent;

    await terminalController.openClaude(
      title: title,
      workingDirectory: agent.workingDirectory,
      addDirectories: agent.addDirectories,
      prompt: agent.prompt,
      sessionId: agent.sessionId,
    );
    checkAlignmentStore.startedId = result.success.run.id;
    await refresh();
  }

  void startCreatingGroup() {
    _openGroupForm(id: null, title: '', description: '');
  }

  void startEditingGroup(PrincipleGroupEntity group) {
    _openGroupForm(
      id: group.id,
      title: group.title,
      description: group.description,
    );
  }

  void _openGroupForm({
    required String? id,
    required String title,
    required String description,
  }) {
    groupStore.titleController.text = title;
    groupStore.descriptionController.text = description;
    groupStore.editingGroupId = id;
    groupStore.isSubmitting = false;
    groupStore.failure = null;
    groupStore.isDone = false;
  }

  Future<void> saveGroup() async {
    if (!(groupStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    groupStore.isSubmitting = true;
    groupStore.failure = null;

    final result = await repository.savePrincipleGroup(
      SavePrincipleGroupParamsEntity(
        id: groupStore.editingGroupId,
        title: groupStore.titleController.text,
        description: groupStore.descriptionController.text,
      ),
    );

    groupStore.isSubmitting = false;

    if (result.isFailure) {
      groupStore.failure = result.failure;
      result.failure.throwError();
    }

    groupStore.isDone = true;
    await refresh();
  }

  Future<void> deleteGroup(String id) async {
    final result = await repository.deletePrincipleGroup(id);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await refresh();
  }

  void startCreating() {
    newPrincipleStore.titleController.clear();
    newPrincipleStore.isSubmitting = false;
    newPrincipleStore.failure = null;
    newPrincipleStore.createdPrincipleId = null;
  }

  Future<void> createPrinciple() async {
    if (!(newPrincipleStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    newPrincipleStore.isSubmitting = true;
    newPrincipleStore.failure = null;

    final result = await repository.createPrinciple(
      CreatePrincipleParamsEntity(
        title: newPrincipleStore.titleController.text,
      ),
    );

    if (result.isFailure) {
      newPrincipleStore.isSubmitting = false;
      newPrincipleStore.failure = result.failure;
      result.failure.throwError();
    }

    newPrincipleStore.isSubmitting = false;
    newPrincipleStore.createdPrincipleId = result.success.id;
    await refresh();
  }
}
