import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/project_activity_entity.dart';

class ProjectActivityStore extends ChangeNotifier
    implements ValueListenable<ProjectActivityStoreState> {
  StreamSubscription<Result<ProjectActivityEntity>>? subscription;

  ProjectActivityStoreState _state = ProjectActivityStoreState.initial();
  Set<String> _expandedPaths = {};
  Set<String> _collapsedFolders = {};
  var _showsFolders = true;
  var _showsAgentRuns = false;

  ProjectActivityStoreState get state => _state;

  set state(ProjectActivityStoreState value) {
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
  ProjectActivityStoreState get value => _state;

  @override
  void dispose() {
    unawaited(subscription?.cancel());
    super.dispose();
  }
}

sealed class ProjectActivityStoreState {
  const ProjectActivityStoreState();

  factory ProjectActivityStoreState.initial() =
      ProjectActivityStoreInitialState;

  factory ProjectActivityStoreState.loading() =
      ProjectActivityStoreLoadingState;

  factory ProjectActivityStoreState.failure(Failure failure) =
      ProjectActivityStoreFailureState;

  factory ProjectActivityStoreState.success(
    ProjectActivityEntity workspace,
  ) = ProjectActivityStoreSuccessState;
}

class ProjectActivityStoreInitialState extends ProjectActivityStoreState {
  const ProjectActivityStoreInitialState();
}

class ProjectActivityStoreLoadingState extends ProjectActivityStoreState {
  const ProjectActivityStoreLoadingState();
}

class ProjectActivityStoreFailureState extends ProjectActivityStoreState {
  const ProjectActivityStoreFailureState(this.failure);

  final Failure failure;
}

class ProjectActivityStoreSuccessState extends ProjectActivityStoreState {
  const ProjectActivityStoreSuccessState(this.workspace);

  final ProjectActivityEntity workspace;
}
