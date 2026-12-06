import '../../../domain/dto/entities/harness_tree_entity.dart';
import '../../../domain/dto/params/create_group_params_entity.dart';
import '../../../domain/dto/params/create_setup_params_entity.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/harness_layer_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'harness_store.dart';
import 'layer_form_store.dart';

class HarnessController {
  final HarnessLayerRepository repository;
  final DesktopRepository desktopRepository;
  final HarnessStore store;
  final LayerFormStore formStore;
  final TerminalController terminalController;

  const HarnessController(
    this.repository,
    this.desktopRepository, {
    required this.store,
    required this.formStore,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is HarnessStoreInitialState) {
      store.state = HarnessStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = HarnessStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getTree();

    if (result.isFailure) {
      store.state = HarnessStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = HarnessStoreState.success(result.success);
  }

  void startSetupForm() {
    formStore.pathController.clear();
    resetForm();
  }

  void startGroupForm() {
    final state = store.state;

    formStore.nameController.clear();
    formStore.setupId = state is HarnessStoreSuccessState
        ? state.tree.setups.firstOrNull?.setup.id
        : null;
    resetForm();
  }

  void resetForm() {
    formStore.isSubmitting = false;
    formStore.failure = null;
    formStore.isCreated = false;
  }

  void selectSetup(String? setupId) {
    formStore.setupId = setupId;
  }

  Future<void> createSetup() async {
    if (!(formStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    formStore.isSubmitting = true;
    formStore.failure = null;

    final result = await repository.createSetup(
      CreateSetupParamsEntity(
        templateDirectory: formStore.pathController.text,
      ),
    );

    if (result.isFailure) {
      formStore.isSubmitting = false;
      formStore.failure = result.failure;
      result.failure.throwError();
    }

    formStore.isSubmitting = false;
    formStore.isCreated = true;
    await refresh();
  }

  Future<void> createGroup() async {
    final setupId = formStore.setupId;

    if (!(formStore.formKey.currentState?.validate() ?? false) ||
        setupId == null) {
      return;
    }

    formStore.isSubmitting = true;
    formStore.failure = null;

    final result = await repository.createGroup(
      CreateGroupParamsEntity(
        name: formStore.nameController.text,
        setupId: setupId,
      ),
    );

    if (result.isFailure) {
      formStore.isSubmitting = false;
      formStore.failure = result.failure;
      result.failure.throwError();
    }

    formStore.isSubmitting = false;
    formStore.isCreated = true;
    await refresh();
  }

  Future<void> openFile(String path) async {
    final result = await desktopRepository.openFile(path);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> openInAndroidStudio(String folder) async {
    final result = await desktopRepository.openInAndroidStudio(folder);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> askClaudeInSetup(SetupNodeEntity node, {required String title}) {
    return terminalController.openClaude(
      title: '${node.setup.name} · $title',
      workingDirectory: node.setup.templateDirectory,
    );
  }

  Future<void> askClaudeWithGroup(
    GroupNodeEntity node, {
    required String title,
  }) {
    return terminalController.openClaude(
      title: '${node.group.name} · $title',
      workingDirectory: node.group.directory,
      addDirectories: [for (final project in node.projects) project.path],
    );
  }
}
