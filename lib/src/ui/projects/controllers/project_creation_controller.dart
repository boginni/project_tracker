import 'dart:async';
import '../../../domain/dto/params/add_project_params_entity.dart';
import '../../../domain/dto/params/create_project_params_entity.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/harness_layer_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import 'add_project_store.dart';
import 'new_project_store.dart';

class ProjectCreationController {
  const ProjectCreationController(
    this.repository,
    this.layerRepository,
    this.desktopRepository, {
    required this.addProjectStore,
    required this.newProjectStore,
  });

  final ProjectRepository repository;
  final HarnessLayerRepository layerRepository;
  final DesktopRepository desktopRepository;
  final AddProjectStore addProjectStore;
  final NewProjectStore newProjectStore;

  void startAddingProject() {
    addProjectStore.pathController.clear();
    addProjectStore.isSubmitting = false;
    addProjectStore.failure = null;
    addProjectStore.isAdded = false;
  }

  Future<void> pickProjectFolder() async {
    final result = await desktopRepository.pickFolder();

    if (result.isFailure) {
      addProjectStore.failure = result.failure;
      result.failure.throwError();
    }

    if (result.success case final folder?) {
      addProjectStore.pathController.text = folder;
      addProjectStore.failure = null;
    }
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
  }
}
