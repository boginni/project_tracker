import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_action_result_entity.dart';
import '../../../domain/dto/entities/project_changes_entity.dart';

class CommitReviewStore extends ChangeNotifier
    implements ValueListenable<CommitReviewStoreState> {
  final Map<String, TextEditingController> messageControllers = {};

  CommitReviewStoreState _state = CommitReviewStoreState.initial();
  Set<String> _expandedPaths = {};
  bool _isCommitting = false;
  List<GitActionResultEntity> _results = [];

  CommitReviewStoreState get state => _state;

  set state(CommitReviewStoreState value) {
    _state = value;
    notifyListeners();
  }

  Set<String> get expandedPaths => _expandedPaths;

  set expandedPaths(Set<String> value) {
    _expandedPaths = value;
    notifyListeners();
  }

  bool get isCommitting => _isCommitting;

  set isCommitting(bool value) {
    _isCommitting = value;
    notifyListeners();
  }

  List<GitActionResultEntity> get results => _results;

  set results(List<GitActionResultEntity> value) {
    _results = value;
    notifyListeners();
  }

  TextEditingController messageControllerOf(String projectName) =>
      messageControllers.putIfAbsent(projectName, TextEditingController.new);

  @override
  CommitReviewStoreState get value => _state;

  @override
  void dispose() {
    for (final controller in messageControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }
}

sealed class CommitReviewStoreState {
  const CommitReviewStoreState();

  factory CommitReviewStoreState.initial() = CommitReviewStoreInitialState;

  factory CommitReviewStoreState.loading() = CommitReviewStoreLoadingState;

  factory CommitReviewStoreState.failure(Failure failure) =
      CommitReviewStoreFailureState;

  factory CommitReviewStoreState.success(List<ProjectChangesEntity> changes) =
      CommitReviewStoreSuccessState;
}

class CommitReviewStoreInitialState extends CommitReviewStoreState {
  const CommitReviewStoreInitialState();
}

class CommitReviewStoreLoadingState extends CommitReviewStoreState {
  const CommitReviewStoreLoadingState();
}

class CommitReviewStoreFailureState extends CommitReviewStoreState {
  const CommitReviewStoreFailureState(this.failure);

  final Failure failure;
}

class CommitReviewStoreSuccessState extends CommitReviewStoreState {
  const CommitReviewStoreSuccessState(this.changes);

  final List<ProjectChangesEntity> changes;
}
