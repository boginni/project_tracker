import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/feature_map_entity.dart';
import '../entities/feature_graph_selection_entity.dart';

class FeaturesStore extends ChangeNotifier
    implements ValueListenable<FeaturesStoreState> {
  FeaturesStoreState _state = FeaturesStoreState.initial();
  FeatureGraphSelectionEntity? _selection;

  FeaturesStoreState get state => _state;

  FeatureGraphSelectionEntity? get selection => _selection;

  set state(FeaturesStoreState value) {
    _state = value;
    notifyListeners();
  }

  set selection(FeatureGraphSelectionEntity? value) {
    _selection = value;
    notifyListeners();
  }

  @override
  FeaturesStoreState get value => _state;
}

sealed class FeaturesStoreState {
  const FeaturesStoreState();

  factory FeaturesStoreState.initial() = FeaturesStoreInitialState;

  factory FeaturesStoreState.loading() = FeaturesStoreLoadingState;

  factory FeaturesStoreState.failure(Failure failure) =
      FeaturesStoreFailureState;

  factory FeaturesStoreState.empty() = FeaturesStoreEmptyState;

  factory FeaturesStoreState.success(FeatureMapEntity map) =
      FeaturesStoreSuccessState;
}

class FeaturesStoreInitialState extends FeaturesStoreState {
  const FeaturesStoreInitialState();
}

class FeaturesStoreLoadingState extends FeaturesStoreState {
  const FeaturesStoreLoadingState();
}

class FeaturesStoreFailureState extends FeaturesStoreState {
  const FeaturesStoreFailureState(this.failure);

  final Failure failure;
}

class FeaturesStoreEmptyState extends FeaturesStoreState {
  const FeaturesStoreEmptyState();
}

class FeaturesStoreSuccessState extends FeaturesStoreState {
  const FeaturesStoreSuccessState(this.map);

  final FeatureMapEntity map;
}
