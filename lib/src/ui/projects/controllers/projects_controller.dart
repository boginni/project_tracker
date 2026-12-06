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
    addProjectStore.state = AddProjectStoreState.idle();
  }

  Future<void> addProject(String path) async {
    addProjectStore.state = AddProjectStoreState.loading();

    final result = await repository.addProject(
      AddProjectParamsEntity(path: path),
    );

    if (result.isFailure) {
      addProjectStore.state = AddProjectStoreState.failure(result.failure);
      result.failure.throwError();
    }

    addProjectStore.state = AddProjectStoreState.success();
    await refresh();
  }

  Future<void> startCreatingProject() async {
    newProjectStore.state = NewProjectStoreState.loading();

    final result = await layerRepository.getTree();

    if (result.isFailure) {
      result.failure.throwError();
    }

    newProjectStore.state = NewProjectStoreState.ready(result.success);
  }

  Future<void> createProject(CreateProjectParamsEntity params) async {
    final state = newProjectStore.state;

    if (state is! NewProjectStoreReadyState) {
      return;
    }

    newProjectStore.state = NewProjectStoreState.submitting(state.tree);

    final result = await repository.createProject(params);

    if (result.isFailure) {
      newProjectStore.state = NewProjectStoreState.ready(
        state.tree,
        failure: result.failure,
      );
      result.failure.throwError();
    }

    newProjectStore.state = NewProjectStoreState.created(result.success.name);
    await refresh();
  }
}
