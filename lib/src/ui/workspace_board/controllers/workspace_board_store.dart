import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/workspace_board_entity.dart';

class WorkspaceBoardStore extends ChangeNotifier
    implements ValueListenable<WorkspaceBoardStoreState> {
  WorkspaceBoardStoreState _state = WorkspaceBoardStoreState.initial();

  StreamSubscription<Result<void>>? changesSubscription;

  WorkspaceBoardStoreState get state => _state;

  set state(WorkspaceBoardStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceBoardStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }
}

sealed class WorkspaceBoardStoreState {
  const WorkspaceBoardStoreState();

  factory WorkspaceBoardStoreState.initial() = WorkspaceBoardStoreInitialState;

  factory WorkspaceBoardStoreState.loading() = WorkspaceBoardStoreLoadingState;

  factory WorkspaceBoardStoreState.failure(Failure failure) =
      WorkspaceBoardStoreFailureState;

  factory WorkspaceBoardStoreState.success(WorkspaceBoardEntity board) =
      WorkspaceBoardStoreSuccessState;
}

class WorkspaceBoardStoreInitialState extends WorkspaceBoardStoreState {
  const WorkspaceBoardStoreInitialState();
}

class WorkspaceBoardStoreLoadingState extends WorkspaceBoardStoreState {
  const WorkspaceBoardStoreLoadingState();
}

class WorkspaceBoardStoreFailureState extends WorkspaceBoardStoreState {
  const WorkspaceBoardStoreFailureState(this.failure);

  final Failure failure;
}

class WorkspaceBoardStoreSuccessState extends WorkspaceBoardStoreState {
  const WorkspaceBoardStoreSuccessState(this.board);

  final WorkspaceBoardEntity board;
}
