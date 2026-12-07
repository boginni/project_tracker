import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/proposal_detail_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';

class ProposalDetailStore extends ChangeNotifier
    implements ValueListenable<ProposalDetailStoreState> {
  ProposalDetailStoreState _state = ProposalDetailStoreState.initial();
  Map<String, FixModeEnum> _selection = {};

  ProposalDetailStoreState get state => _state;

  Map<String, FixModeEnum> get selection => _selection;

  set selection(Map<String, FixModeEnum> value) {
    _selection = value;
    notifyListeners();
  }

  set state(ProposalDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  ProposalDetailStoreState get value => _state;
}

sealed class ProposalDetailStoreState {
  const ProposalDetailStoreState();

  factory ProposalDetailStoreState.initial() = ProposalDetailStoreInitialState;

  factory ProposalDetailStoreState.loading() = ProposalDetailStoreLoadingState;

  factory ProposalDetailStoreState.failure(Failure failure) =
      ProposalDetailStoreFailureState;

  factory ProposalDetailStoreState.success(ProposalDetailEntity detail) =
      ProposalDetailStoreSuccessState;
}

class ProposalDetailStoreInitialState extends ProposalDetailStoreState {
  const ProposalDetailStoreInitialState();
}

class ProposalDetailStoreLoadingState extends ProposalDetailStoreState {
  const ProposalDetailStoreLoadingState();
}

class ProposalDetailStoreFailureState extends ProposalDetailStoreState {
  const ProposalDetailStoreFailureState(this.failure);

  final Failure failure;
}

class ProposalDetailStoreSuccessState extends ProposalDetailStoreState {
  const ProposalDetailStoreSuccessState(this.detail);

  final ProposalDetailEntity detail;
}
