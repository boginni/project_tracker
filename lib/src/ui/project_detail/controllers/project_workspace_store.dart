import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/project_workspace_entity.dart';

class ProjectWorkspaceStore extends ChangeNotifier
    implements ValueListenable<ProjectWorkspaceStoreState> {
  StreamSubscription<Result<ProjectWorkspaceEntity>>? subscription;

  ProjectWorkspaceStoreState _state = ProjectWorkspaceStoreState.initial();
  Set<String> _expandedPaths = {};
  Set<String> _collapsedFolders = {};
  var _showsFolders = true;
  var _showsAgentRuns = false;

  ProjectWorkspaceStoreState get state => _state;

  set state(ProjectWorkspaceStoreState value) {
    _state = value;
    notifyListeners();
  }

  Set<String> get expandedPaths => _expandedPaths;

  set expandedPaths(Set<String> value) {
    _expandedPaths = value;
    notifyListeners();
  }

  Set<String> get collapsedFolders => _collapsedFolders;

  set collapsedFolders(Set<String> value) {
    _collapsedFolders = value;
    notifyListeners();
  }

  bool get showsFolders => _showsFolders;

  set showsFolders(bool value) {
    _showsFolders = value;
    notifyListeners();
  }

  bool get showsAgentRuns => _showsAgentRuns;

  set showsAgentRuns(bool value) {
    _showsAgentRuns = value;
    notifyListeners();
  }

  @override
  ProjectWorkspaceStoreState get value => _state;

  @override
  void dispose() {
    unawaited(subscription?.cancel());
    super.dispose();
  }
}

sealed class ProjectWorkspaceStoreState {
  const ProjectWorkspaceStoreState();

  factory ProjectWorkspaceStoreState.initial() =
      ProjectWorkspaceStoreInitialState;

  factory ProjectWorkspaceStoreState.loading() =
      ProjectWorkspaceStoreLoadingState;

  factory ProjectWorkspaceStoreState.failure(Failure failure) =
      ProjectWorkspaceStoreFailureState;

  factory ProjectWorkspaceStoreState.success(
    ProjectWorkspaceEntity workspace,
  ) = ProjectWorkspaceStoreSuccessState;
}

class ProjectWorkspaceStoreInitialState extends ProjectWorkspaceStoreState {
  const ProjectWorkspaceStoreInitialState();
}

class ProjectWorkspaceStoreLoadingState extends ProjectWorkspaceStoreState {
  const ProjectWorkspaceStoreLoadingState();
}

class ProjectWorkspaceStoreFailureState extends ProjectWorkspaceStoreState {
  const ProjectWorkspaceStoreFailureState(this.failure);

  final Failure failure;
}

class ProjectWorkspaceStoreSuccessState extends ProjectWorkspaceStoreState {
  const ProjectWorkspaceStoreSuccessState(this.workspace);

  final ProjectWorkspaceEntity workspace;
}
