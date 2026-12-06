import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/harness_history_entity.dart';

class VersionsStore extends ChangeNotifier
    implements ValueListenable<VersionsStoreState> {
  VersionsStoreState _state = VersionsStoreState.initial();
  Set<String> _expandedPaths = {};

  VersionsStoreState get state => _state;

  Set<String> get expandedPaths => _expandedPaths;

  set state(VersionsStoreState value) {
    _state = value;
    notifyListeners();
  }

  set expandedPaths(Set<String> value) {
    _expandedPaths = value;
    notifyListeners();
  }

  @override
  VersionsStoreState get value => _state;
}

sealed class VersionsStoreState {
  const VersionsStoreState();

  factory VersionsStoreState.initial() = VersionsStoreInitialState;

  factory VersionsStoreState.loading() = VersionsStoreLoadingState;

  factory VersionsStoreState.failure(Failure failure) =
      VersionsStoreFailureState;

  factory VersionsStoreState.success(HarnessHistoryEntity history) =
      VersionsStoreSuccessState;
}

class VersionsStoreInitialState extends VersionsStoreState {
  const VersionsStoreInitialState();
}

class VersionsStoreLoadingState extends VersionsStoreState {
  const VersionsStoreLoadingState();
}

class VersionsStoreFailureState extends VersionsStoreState {
  const VersionsStoreFailureState(this.failure);

  final Failure failure;
}

class VersionsStoreSuccessState extends VersionsStoreState {
  const VersionsStoreSuccessState(this.history);

  final HarnessHistoryEntity history;
}
