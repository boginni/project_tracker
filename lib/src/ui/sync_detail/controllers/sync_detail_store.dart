import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:markdown_diff/markdown_diff.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';

class SyncDetailStore extends ChangeNotifier
    implements ValueListenable<SyncDetailStoreState> {
  StreamSubscription<Result<void>>? changesSubscription;
  final claudeMdDiffControllers = <String, MarkdownDiffController>{};

  SyncDetailStoreState _state = SyncDetailStoreState.initial();
  Set<String> _expandedProjects = {};
  Set<String> _refactorSelection = {};
  Set<String> _expandedAgents = {};
  bool _isProcedureExpanded = false;

  SyncDetailStoreState get state => _state;

  Set<String> get expandedProjects => _expandedProjects;

  Set<String> get refactorSelection => _refactorSelection;

  Set<String> get expandedAgents => _expandedAgents;

  bool get isProcedureExpanded => _isProcedureExpanded;

  set expandedAgents(Set<String> value) {
    _expandedAgents = value;
    notifyListeners();
  }

  set isProcedureExpanded(bool value) {
    _isProcedureExpanded = value;
    notifyListeners();
  }

  set state(SyncDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  set expandedProjects(Set<String> value) {
    _expandedProjects = value;
    notifyListeners();
  }

  set refactorSelection(Set<String> value) {
    _refactorSelection = value;
    notifyListeners();
  }

  @override
  SyncDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    for (final controller in claudeMdDiffControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

sealed class SyncDetailStoreState {
  const SyncDetailStoreState();

  factory SyncDetailStoreState.initial() = SyncDetailStoreInitialState;

  factory SyncDetailStoreState.loading() = SyncDetailStoreLoadingState;

  factory SyncDetailStoreState.failure(Failure failure) =
      SyncDetailStoreFailureState;

  factory SyncDetailStoreState.success(SyncDetailEntity detail) =
      SyncDetailStoreSuccessState;
}

class SyncDetailStoreInitialState extends SyncDetailStoreState {
  const SyncDetailStoreInitialState();
}

class SyncDetailStoreLoadingState extends SyncDetailStoreState {
  const SyncDetailStoreLoadingState();
}

class SyncDetailStoreFailureState extends SyncDetailStoreState {
  const SyncDetailStoreFailureState(this.failure);

  final Failure failure;
}

class SyncDetailStoreSuccessState extends SyncDetailStoreState {
  const SyncDetailStoreSuccessState(this.detail);

  final SyncDetailEntity detail;
}
