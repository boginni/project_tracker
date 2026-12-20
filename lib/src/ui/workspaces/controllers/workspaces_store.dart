import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/workspace_entity.dart';

class WorkspacesStore extends ChangeNotifier
    implements ValueListenable<WorkspacesStoreState> {
  WorkspacesStoreState _state = WorkspacesStoreState.initial();

  WorkspacesStoreState get state => _state;

  set state(WorkspacesStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspacesStoreState get value => _state;
}

sealed class WorkspacesStoreState {
  const WorkspacesStoreState();

  factory WorkspacesStoreState.initial() = WorkspacesStoreInitialState;

  factory WorkspacesStoreState.loading() = WorkspacesStoreLoadingState;

  factory WorkspacesStoreState.failure(Failure failure) =
      WorkspacesStoreFailureState;

  factory WorkspacesStoreState.empty() = WorkspacesStoreEmptyState;

  factory WorkspacesStoreState.success(List<WorkspaceEntity> workspaces) =
      WorkspacesStoreSuccessState;
}

class WorkspacesStoreInitialState extends WorkspacesStoreState {
  const WorkspacesStoreInitialState();
}

class WorkspacesStoreLoadingState extends WorkspacesStoreState {
  const WorkspacesStoreLoadingState();
}

class WorkspacesStoreFailureState extends WorkspacesStoreState {
  const WorkspacesStoreFailureState(this.failure);

  final Failure failure;
}

class WorkspacesStoreEmptyState extends WorkspacesStoreState {
  const WorkspacesStoreEmptyState();
}

class WorkspacesStoreSuccessState extends WorkspacesStoreState {
  const WorkspacesStoreSuccessState(this.workspaces);

  final List<WorkspaceEntity> workspaces;
}
