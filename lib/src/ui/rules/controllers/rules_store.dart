import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/rule_overview_entity.dart';

class RulesStore extends ChangeNotifier
    implements ValueListenable<RulesStoreState> {
  RulesStoreState _state = RulesStoreState.initial();

  RulesStoreState get state => _state;

  set state(RulesStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  RulesStoreState get value => _state;
}

sealed class RulesStoreState {
  const RulesStoreState();

  factory RulesStoreState.initial() = RulesStoreInitialState;

  factory RulesStoreState.loading() = RulesStoreLoadingState;

  factory RulesStoreState.failure(Failure failure) = RulesStoreFailureState;

  factory RulesStoreState.empty() = RulesStoreEmptyState;

  factory RulesStoreState.success(List<RuleOverviewEntity> rules) =
      RulesStoreSuccessState;
}

class RulesStoreInitialState extends RulesStoreState {
  const RulesStoreInitialState();
}

class RulesStoreLoadingState extends RulesStoreState {
  const RulesStoreLoadingState();
}

class RulesStoreFailureState extends RulesStoreState {
  const RulesStoreFailureState(this.failure);

  final Failure failure;
}

class RulesStoreEmptyState extends RulesStoreState {
  const RulesStoreEmptyState();
}

class RulesStoreSuccessState extends RulesStoreState {
  const RulesStoreSuccessState(this.rules);

  final List<RuleOverviewEntity> rules;
}
