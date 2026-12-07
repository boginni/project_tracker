import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/agents_overview_entity.dart';
import 'agents_view_mode_enum.dart';

class AgentsStore extends ChangeNotifier
    implements ValueListenable<AgentsStoreState> {
  AgentsStoreState _state = AgentsStoreState.initial();
  AgentsViewModeEnum _viewMode = AgentsViewModeEnum.list;
  StreamSubscription<void>? subscription;

  AgentsStoreState get state => _state;

  AgentsViewModeEnum get viewMode => _viewMode;

  set state(AgentsStoreState value) {
    _state = value;
    notifyListeners();
  }

  set viewMode(AgentsViewModeEnum value) {
    _viewMode = value;
    notifyListeners();
  }

  @override
  AgentsStoreState get value => _state;

  @override
  void dispose() {
    unawaited(subscription?.cancel());
    super.dispose();
  }
}

sealed class AgentsStoreState {
  const AgentsStoreState();

  factory AgentsStoreState.initial() = AgentsStoreInitialState;

  factory AgentsStoreState.loading() = AgentsStoreLoadingState;

  factory AgentsStoreState.failure(Failure failure) = AgentsStoreFailureState;

  factory AgentsStoreState.success(AgentsOverviewEntity overview) =
      AgentsStoreSuccessState;
}

class AgentsStoreInitialState extends AgentsStoreState {
  const AgentsStoreInitialState();
}

class AgentsStoreLoadingState extends AgentsStoreState {
  const AgentsStoreLoadingState();
}

class AgentsStoreFailureState extends AgentsStoreState {
  const AgentsStoreFailureState(this.failure);

  final Failure failure;
}

class AgentsStoreSuccessState extends AgentsStoreState {
  const AgentsStoreSuccessState(this.overview);

  final AgentsOverviewEntity overview;
}
