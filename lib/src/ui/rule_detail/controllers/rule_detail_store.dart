import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/rule_overview_entity.dart';

class RuleDetailStore extends ChangeNotifier
    implements ValueListenable<RuleDetailStoreState> {
  StreamSubscription<Result<void>>? changesSubscription;

  RuleDetailStoreState _state = RuleDetailStoreState.initial();
  Set<String> _selection = {};

  Set<String> get selection => _selection;

  set selection(Set<String> value) {
    _selection = value;
    notifyListeners();
  }

  RuleDetailStoreState get state => _state;

  set state(RuleDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  RuleDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }
}

sealed class RuleDetailStoreState {
  const RuleDetailStoreState();

  factory RuleDetailStoreState.initial() = RuleDetailStoreInitialState;

  factory RuleDetailStoreState.loading() = RuleDetailStoreLoadingState;

  factory RuleDetailStoreState.failure(Failure failure) =
      RuleDetailStoreFailureState;

  factory RuleDetailStoreState.success(RuleOverviewEntity overview) =
      RuleDetailStoreSuccessState;
}

class RuleDetailStoreInitialState extends RuleDetailStoreState {
  const RuleDetailStoreInitialState();
}

class RuleDetailStoreLoadingState extends RuleDetailStoreState {
  const RuleDetailStoreLoadingState();
}

class RuleDetailStoreFailureState extends RuleDetailStoreState {
  const RuleDetailStoreFailureState(this.failure);

  final Failure failure;
}

class RuleDetailStoreSuccessState extends RuleDetailStoreState {
  const RuleDetailStoreSuccessState(this.overview);

  final RuleOverviewEntity overview;
}
