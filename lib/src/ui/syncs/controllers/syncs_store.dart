import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';

class SyncsStore extends ChangeNotifier
    implements ValueListenable<SyncsStoreState> {
  SyncsStoreState _state = SyncsStoreState.initial();

  SyncsStoreState get state => _state;

  set state(SyncsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  SyncsStoreState get value => _state;
}

sealed class SyncsStoreState {
  const SyncsStoreState();

  factory SyncsStoreState.initial() = SyncsStoreInitialState;

  factory SyncsStoreState.loading() = SyncsStoreLoadingState;

  factory SyncsStoreState.failure(Failure failure) = SyncsStoreFailureState;

  factory SyncsStoreState.empty() = SyncsStoreEmptyState;

  factory SyncsStoreState.success(List<SyncDetailEntity> syncs) =
      SyncsStoreSuccessState;
}

class SyncsStoreInitialState extends SyncsStoreState {
  const SyncsStoreInitialState();
}

class SyncsStoreLoadingState extends SyncsStoreState {
  const SyncsStoreLoadingState();
}

class SyncsStoreFailureState extends SyncsStoreState {
  const SyncsStoreFailureState(this.failure);

  final Failure failure;
}

class SyncsStoreEmptyState extends SyncsStoreState {
  const SyncsStoreEmptyState();
}

class SyncsStoreSuccessState extends SyncsStoreState {
  const SyncsStoreSuccessState(this.syncs);

  final List<SyncDetailEntity> syncs;
}
