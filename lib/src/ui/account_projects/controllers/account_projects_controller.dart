import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/account_project_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/account_project_repository.dart';
import 'account_projects_store.dart';

class AccountProjectsController {
  const AccountProjectsController(this.repository, {required this.store});

  final AccountProjectRepository repository;
  final AccountProjectsStore store;

  Future<void> init() async {
    store.selectedNames = const {};
    store.cloneResults = const {};
    store.state = AccountProjectsStoreState.loading();

    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getProjects();

    if (result.isFailure) {
      _showFailure(result.failure);

      return;
    }

    final projects = result.success;

    store.state = projects.isEmpty
        ? AccountProjectsStoreState.empty()
        : AccountProjectsStoreState.success(projects);
  }

  void toggle(AccountProjectEntity project) {
    if (project.canBeCloned == false) {
      return;
    }

    final selected = {...store.selectedNames};

    if (selected.remove(project.name) == false) {
      selected.add(project.name);
    }

    store.selectedNames = selected;
  }

  void toggleAll() {
    final state = store.state;

    if (state is! AccountProjectsStoreSuccessState) {
      return;
    }

    final clonable = {
      for (final project in state.projects.where(_canBeCloned)) project.name,
    };

    store.selectedNames = store.selectedNames.containsAll(clonable)
        ? const {}
        : clonable;
  }

  Future<void> saveLocalProjects() async {
    store.isSaving = true;

    final result = await repository.saveLocalProjects();

    store.isSaving = false;

    if (result.isFailure) {
      _showFailure(result.failure);

      return;
    }

    await refresh();
  }

  Future<void> addSelected() async {
    final projects = store.projectsToAdd;

    if (projects.isEmpty) {
      return;
    }

    store.isAdding = true;

    final result = await repository.addProjects(projects);

    store.isAdding = false;

    if (result.isFailure) {
      _showFailure(result.failure);

      return;
    }

    store.selectedNames = const {};

    await refresh();
  }

  Future<void> cloneSelected() async {
    final state = store.state;

    if (state is! AccountProjectsStoreSuccessState) {
      return;
    }

    final projects = state.projects.where((project) {
      final isSelected = store.selectedNames.contains(project.name);

      return isSelected && project.canBeCloned;
    }).toList();

    store.isCloning = true;

    final result = await repository.cloneProjects(projects);

    store.isCloning = false;

    if (result.isFailure) {
      _showFailure(result.failure);

      return;
    }

    store.cloneResults = {
      for (final cloneResult in result.success)
        cloneResult.repository.name: cloneResult,
    };

    final failedResults = result.success.where(
      (cloneResult) => cloneResult.isSuccess == false,
    );

    store.selectedNames = {
      for (final cloneResult in failedResults) cloneResult.repository.name,
    };

    await refresh();
  }

  /// Shows [failure], reporting only the unexpected ones.
  ///
  /// [SignedOutFailure] and [AccountNotConfiguredFailure] are screens of
  /// their own, not errors.
  void _showFailure(Failure failure) {
    store.state = AccountProjectsStoreState.failure(failure);

    final isExpected =
        failure is SignedOutFailure || failure is AccountNotConfiguredFailure;

    if (isExpected == false) {
      failure.throwError();
    }
  }

  bool _canBeCloned(AccountProjectEntity project) => project.canBeCloned;
}
