import '../../../domain/dto/params/add_project_params_entity.dart';
import '../../../domain/dto/params/create_project_params_entity.dart';
import '../../../domain/repositories/harness_layer_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import 'add_project_store.dart';
import 'new_project_store.dart';
import 'projects_store.dart';

class ProjectsController {
  final ProjectRepository repository;
  final HarnessLayerRepository layerRepository;
  final ProjectsStore store;
  final AddProjectStore addProjectStore;
  final NewProjectStore newProjectStore;

  const ProjectsController(
    this.repository,
    this.layerRepository, {
    required this.store,
    required this.addProjectStore,
    required this.newProjectStore,
  });

  Future<void> init() async {
    if (store.state is ProjectsStoreInitialState) {
      store.state = ProjectsStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = ProjectsStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getProjectOverviews();

    if (result.isFailure) {
      store.state = ProjectsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    if (result.success.isEmpty) {
      store.state = ProjectsStoreState.empty();
      return;
    }

    store.state = ProjectsStoreState.success(result.success);
  }

  void startAddingProject() {
    addProjectStore.pathController.clear();
    addProjectStore.isSubmitting = false;
    addProjectStore.failure = null;
    addProjectStore.isAdded = false;
  }

  Future<void> addProject() async {
    if (!(addProjectStore.formKey.currentState?.validate() ?? false)) {
      return;
    }

    addProjectStore.isSubmitting = true;
    addProjectStore.failure = null;

    final result = await repository.addProject(
      AddProjectParamsEntity(path: addProjectStore.pathController.text),
    );

    if (result.isFailure) {
      addProjectStore.isSubmitting = false;
      addProjectStore.failure = result.failure;
      result.failure.throwError();
    }

    addProjectStore.isSubmitting = false;
    addProjectStore.isAdded = true;
    await refresh();
  }

  Future<void> startCreatingProject() async {
    newProjectStore.nameController.clear();
    newProjectStore.parent = null;
    newProjectStore.state = NewProjectStoreState.loading();

    final result = await layerRepository.getTree();

    if (result.isFailure) {
      newProjectStore.state = NewProjectStoreState.failure(result.failure);
      result.failure.throwError();
    }

    newProjectStore.state = NewProjectStoreState.success(result.success);
  }

  void selectParent(String? parent) {
    newProjectStore.parent = parent;
  }

  Future<void> createProject() async {
    final state = newProjectStore.state;
    final parent = newProjectStore.parent;

    if (state is! NewProjectStoreSuccessState ||
        state.isSubmitting ||
        !(newProjectStore.formKey.currentState?.validate() ?? false) ||
        parent == null) {
      return;
    }

    final [kind, id] = parent.split(':');

    newProjectStore.state = NewProjectStoreState.success(
      state.tree,
      isSubmitting: true,
    );

    final result = await repository.createProject(
      CreateProjectParamsEntity(
        name: newProjectStore.nameController.text,
        setupId: kind == 'setup' ? id : null,
        groupId: kind == 'group' ? id : null,
      ),
    );

    if (result.isFailure) {
      newProjectStore.state = NewProjectStoreState.success(
        state.tree,
        submitFailure: result.failure,
      );
      result.failure.throwError();
    }

    newProjectStore.state = NewProjectStoreState.success(
      state.tree,
      createdProjectName: result.success.name,
    );
    await refresh();
  }
}
