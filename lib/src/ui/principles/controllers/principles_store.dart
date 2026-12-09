import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/principle_catalog_entity.dart';

class PrinciplesStore extends ChangeNotifier
    implements ValueListenable<PrinciplesStoreState> {
  PrinciplesStoreState _state = PrinciplesStoreState.initial();

  PrinciplesStoreState get state => _state;

  set state(PrinciplesStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  PrinciplesStoreState get value => _state;
}

sealed class PrinciplesStoreState {
  const PrinciplesStoreState();

  factory PrinciplesStoreState.initial() = PrinciplesStoreInitialState;

  factory PrinciplesStoreState.loading() = PrinciplesStoreLoadingState;

  factory PrinciplesStoreState.failure(Failure failure) =
      PrinciplesStoreFailureState;

  factory PrinciplesStoreState.empty() = PrinciplesStoreEmptyState;

  factory PrinciplesStoreState.success(PrincipleCatalogEntity catalog) =
      PrinciplesStoreSuccessState;
}

class PrinciplesStoreInitialState extends PrinciplesStoreState {
  const PrinciplesStoreInitialState();
}

class PrinciplesStoreLoadingState extends PrinciplesStoreState {
  const PrinciplesStoreLoadingState();
}

class PrinciplesStoreFailureState extends PrinciplesStoreState {
  const PrinciplesStoreFailureState(this.failure);

  final Failure failure;
}

class PrinciplesStoreEmptyState extends PrinciplesStoreState {
  const PrinciplesStoreEmptyState();
}

class PrinciplesStoreSuccessState extends PrinciplesStoreState {
  const PrinciplesStoreSuccessState(this.catalog);

  final PrincipleCatalogEntity catalog;
}
