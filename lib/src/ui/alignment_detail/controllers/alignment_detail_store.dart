import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/alignment_detail_entity.dart';

class AlignmentDetailStore extends ChangeNotifier
    implements ValueListenable<AlignmentDetailStoreState> {
  AlignmentDetailStoreState _state = AlignmentDetailStoreState.initial();
  Set<String> _expandedPrinciples = {};
  bool _isAgentExpanded = false;
  bool _isProcedureExpanded = false;
  StreamSubscription<Result<void>>? changesSubscription;

  AlignmentDetailStoreState get state => _state;

  Set<String> get expandedPrinciples => _expandedPrinciples;

  bool get isAgentExpanded => _isAgentExpanded;

  bool get isProcedureExpanded => _isProcedureExpanded;

  set state(AlignmentDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  set expandedPrinciples(Set<String> value) {
    _expandedPrinciples = value;
    notifyListeners();
  }

  set isAgentExpanded(bool value) {
    _isAgentExpanded = value;
    notifyListeners();
  }

  set isProcedureExpanded(bool value) {
    _isProcedureExpanded = value;
    notifyListeners();
  }

  @override
  AlignmentDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }
}

sealed class AlignmentDetailStoreState {
  const AlignmentDetailStoreState();

  factory AlignmentDetailStoreState.initial() =
      AlignmentDetailStoreInitialState;

  factory AlignmentDetailStoreState.loading() =
      AlignmentDetailStoreLoadingState;

  factory AlignmentDetailStoreState.failure(Failure failure) =
      AlignmentDetailStoreFailureState;

  factory AlignmentDetailStoreState.success(AlignmentDetailEntity detail) =
      AlignmentDetailStoreSuccessState;
}

class AlignmentDetailStoreInitialState extends AlignmentDetailStoreState {
  const AlignmentDetailStoreInitialState();
}

class AlignmentDetailStoreLoadingState extends AlignmentDetailStoreState {
  const AlignmentDetailStoreLoadingState();
}

class AlignmentDetailStoreFailureState extends AlignmentDetailStoreState {
  const AlignmentDetailStoreFailureState(this.failure);

  final Failure failure;
}

class AlignmentDetailStoreSuccessState extends AlignmentDetailStoreState {
  const AlignmentDetailStoreSuccessState(this.detail);

  final AlignmentDetailEntity detail;
}
