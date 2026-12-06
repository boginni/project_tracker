import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/project_detail_entity.dart';

class ProjectDetailStore extends ChangeNotifier
    implements ValueListenable<ProjectDetailStoreState> {
  StreamSubscription<Result<void>>? changesSubscription;

  ProjectDetailStoreState _state = ProjectDetailStoreState.initial();

  ProjectDetailStoreState get state => _state;

  set state(ProjectDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  ProjectDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }
}

sealed class ProjectDetailStoreState {
  const ProjectDetailStoreState();

  factory ProjectDetailStoreState.initial() = ProjectDetailStoreInitialState;

  factory ProjectDetailStoreState.loading() = ProjectDetailStoreLoadingState;

  factory ProjectDetailStoreState.failure(Failure failure) =
      ProjectDetailStoreFailureState;

  factory ProjectDetailStoreState.success(ProjectDetailEntity detail) =
      ProjectDetailStoreSuccessState;

  factory ProjectDetailStoreState.removed() = ProjectDetailStoreRemovedState;
}

class ProjectDetailStoreInitialState extends ProjectDetailStoreState {
  const ProjectDetailStoreInitialState();
}

class ProjectDetailStoreLoadingState extends ProjectDetailStoreState {
  const ProjectDetailStoreLoadingState();
}

class ProjectDetailStoreFailureState extends ProjectDetailStoreState {
  const ProjectDetailStoreFailureState(this.failure);

  final Failure failure;
}

class ProjectDetailStoreSuccessState extends ProjectDetailStoreState {
  const ProjectDetailStoreSuccessState(this.detail);

  final ProjectDetailEntity detail;
}

class ProjectDetailStoreRemovedState extends ProjectDetailStoreState {
  const ProjectDetailStoreRemovedState();
}
