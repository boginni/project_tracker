import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/sync_candidate_entity.dart';
import '../../../domain/dto/entities/sync_detail_entity.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';

class NewSyncStore extends ChangeNotifier
    implements ValueListenable<NewSyncStoreState> {
  NewSyncStoreState _state = NewSyncStoreState.initial();
  SyncModeEnum _mode = SyncModeEnum.audit;
  Set<String> _selection = {};
  Set<String> _groupsAsOne = {};
  bool _isStarting = false;
  String? _startedSyncId;
  SyncDetailEntity? _plan;
  Set<String> _expandedAgents = {};
  bool _isProcedureExpanded = false;

  NewSyncStoreState get state => _state;

  SyncModeEnum get mode => _mode;

  Set<String> get selection => _selection;

  Set<String> get groupsAsOne => _groupsAsOne;

  bool get isStarting => _isStarting;

  String? get startedSyncId => _startedSyncId;

  SyncDetailEntity? get plan => _plan;

  Set<String> get expandedAgents => _expandedAgents;

  bool get isProcedureExpanded => _isProcedureExpanded;

  set plan(SyncDetailEntity? value) {
    _plan = value;
    notifyListeners();
  }

  set expandedAgents(Set<String> value) {
    _expandedAgents = value;
    notifyListeners();
  }

  set isProcedureExpanded(bool value) {
    _isProcedureExpanded = value;
    notifyListeners();
  }

  set state(NewSyncStoreState value) {
    _state = value;
    notifyListeners();
  }

  set mode(SyncModeEnum value) {
    _mode = value;
    notifyListeners();
  }

  set selection(Set<String> value) {
    _selection = value;
    notifyListeners();
  }

  set groupsAsOne(Set<String> value) {
    _groupsAsOne = value;
    notifyListeners();
  }

  set isStarting(bool value) {
    _isStarting = value;
    notifyListeners();
  }

  set startedSyncId(String? value) {
    _startedSyncId = value;
    notifyListeners();
  }

  @override
  NewSyncStoreState get value => _state;
}

sealed class NewSyncStoreState {
  const NewSyncStoreState();

  factory NewSyncStoreState.initial() = NewSyncStoreInitialState;

  factory NewSyncStoreState.loading() = NewSyncStoreLoadingState;

  factory NewSyncStoreState.failure(Failure failure) = NewSyncStoreFailureState;

  factory NewSyncStoreState.success(List<SyncCandidateEntity> candidates) =
      NewSyncStoreSuccessState;
}

class NewSyncStoreInitialState extends NewSyncStoreState {
  const NewSyncStoreInitialState();
}

class NewSyncStoreLoadingState extends NewSyncStoreState {
  const NewSyncStoreLoadingState();
}

class NewSyncStoreFailureState extends NewSyncStoreState {
  const NewSyncStoreFailureState(this.failure);

  final Failure failure;
}

class NewSyncStoreSuccessState extends NewSyncStoreState {
  const NewSyncStoreSuccessState(this.candidates);

  final List<SyncCandidateEntity> candidates;
}
