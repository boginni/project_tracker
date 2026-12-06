import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/harness_tree_entity.dart';

class HarnessStore extends ChangeNotifier
    implements ValueListenable<HarnessStoreState> {
  HarnessStoreState _state = HarnessStoreState.initial();

  HarnessStoreState get state => _state;

  set state(HarnessStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  HarnessStoreState get value => _state;
}

sealed class HarnessStoreState {
  const HarnessStoreState();

  factory HarnessStoreState.initial() = HarnessStoreInitialState;

  factory HarnessStoreState.loading() = HarnessStoreLoadingState;

  factory HarnessStoreState.failure(Failure failure) = HarnessStoreFailureState;

  factory HarnessStoreState.success(HarnessTreeEntity tree) =
      HarnessStoreSuccessState;
}

class HarnessStoreInitialState extends HarnessStoreState {
  const HarnessStoreInitialState();
}

class HarnessStoreLoadingState extends HarnessStoreState {
  const HarnessStoreLoadingState();
}

class HarnessStoreFailureState extends HarnessStoreState {
  const HarnessStoreFailureState(this.failure);

  final Failure failure;
}

class HarnessStoreSuccessState extends HarnessStoreState {
  const HarnessStoreSuccessState(this.tree);

  final HarnessTreeEntity tree;
}
