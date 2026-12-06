import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/harness_version_detail_entity.dart';

class VersionDetailStore extends ChangeNotifier
    implements ValueListenable<VersionDetailStoreState> {
  VersionDetailStoreState _state = VersionDetailStoreState.initial();

  VersionDetailStoreState get state => _state;

  set state(VersionDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  VersionDetailStoreState get value => _state;
}

sealed class VersionDetailStoreState {
  const VersionDetailStoreState();

  factory VersionDetailStoreState.initial() = VersionDetailStoreInitialState;

  factory VersionDetailStoreState.loading() = VersionDetailStoreLoadingState;

  factory VersionDetailStoreState.failure(Failure failure) =
      VersionDetailStoreFailureState;

  factory VersionDetailStoreState.success(HarnessVersionDetailEntity detail) =
      VersionDetailStoreSuccessState;
}

class VersionDetailStoreInitialState extends VersionDetailStoreState {
  const VersionDetailStoreInitialState();
}

class VersionDetailStoreLoadingState extends VersionDetailStoreState {
  const VersionDetailStoreLoadingState();
}

class VersionDetailStoreFailureState extends VersionDetailStoreState {
  const VersionDetailStoreFailureState(this.failure);

  final Failure failure;
}

class VersionDetailStoreSuccessState extends VersionDetailStoreState {
  const VersionDetailStoreSuccessState(this.detail);

  final HarnessVersionDetailEntity detail;
}
