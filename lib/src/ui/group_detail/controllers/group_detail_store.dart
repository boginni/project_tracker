import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/git_counts_entity.dart';
import '../../../domain/dto/entities/project_group_detail_entity.dart';

class GroupDetailStore extends ChangeNotifier
    implements ValueListenable<GroupDetailStoreState> {
  GroupDetailStoreState _state = GroupDetailStoreState.initial();
  Map<String, GitCountsEntity>? _countsByPath;
  bool _isOpenInAgents = false;
  StreamSubscription<List<String>>? openGroupsSubscription;

  GroupDetailStoreState get state => _state;

  set state(GroupDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  /// Each member's git counts, by its folder; null while they load.
  Map<String, GitCountsEntity>? get countsByPath => _countsByPath;

  set countsByPath(Map<String, GitCountsEntity>? value) {
    _countsByPath = value;
    notifyListeners();
  }

  bool get isOpenInAgents => _isOpenInAgents;

  set isOpenInAgents(bool value) {
    _isOpenInAgents = value;
    notifyListeners();
  }

  @override
  GroupDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(openGroupsSubscription?.cancel());
    super.dispose();
  }
}

sealed class GroupDetailStoreState {
  const GroupDetailStoreState();

  factory GroupDetailStoreState.initial() = GroupDetailStoreInitialState;

  factory GroupDetailStoreState.loading() = GroupDetailStoreLoadingState;

  factory GroupDetailStoreState.empty() = GroupDetailStoreEmptyState;

  factory GroupDetailStoreState.failure(Failure failure) =
      GroupDetailStoreFailureState;

  factory GroupDetailStoreState.success(ProjectGroupDetailEntity detail) =
      GroupDetailStoreSuccessState;
}

class GroupDetailStoreInitialState extends GroupDetailStoreState {
  const GroupDetailStoreInitialState();
}

class GroupDetailStoreLoadingState extends GroupDetailStoreState {
  const GroupDetailStoreLoadingState();
}

/// No such group: it was removed, or the link had no id.
class GroupDetailStoreEmptyState extends GroupDetailStoreState {
  const GroupDetailStoreEmptyState();
}

class GroupDetailStoreFailureState extends GroupDetailStoreState {
  const GroupDetailStoreFailureState(this.failure);

  final Failure failure;
}

class GroupDetailStoreSuccessState extends GroupDetailStoreState {
  const GroupDetailStoreSuccessState(this.detail);

  final ProjectGroupDetailEntity detail;
}
