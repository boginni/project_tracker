import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/harness_proposal_entity.dart';

class ProposalsStore extends ChangeNotifier
    implements ValueListenable<ProposalsStoreState> {
  ProposalsStoreState _state = ProposalsStoreState.initial();

  ProposalsStoreState get state => _state;

  set state(ProposalsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  ProposalsStoreState get value => _state;
}

sealed class ProposalsStoreState {
  const ProposalsStoreState();

  factory ProposalsStoreState.initial() = ProposalsStoreInitialState;

  factory ProposalsStoreState.loading() = ProposalsStoreLoadingState;

  factory ProposalsStoreState.failure(Failure failure) =
      ProposalsStoreFailureState;

  factory ProposalsStoreState.empty() = ProposalsStoreEmptyState;

  factory ProposalsStoreState.success(List<HarnessProposalEntity> proposals) =
      ProposalsStoreSuccessState;
}

class ProposalsStoreInitialState extends ProposalsStoreState {
  const ProposalsStoreInitialState();
}

class ProposalsStoreLoadingState extends ProposalsStoreState {
  const ProposalsStoreLoadingState();
}

class ProposalsStoreFailureState extends ProposalsStoreState {
  const ProposalsStoreFailureState(this.failure);

  final Failure failure;
}

class ProposalsStoreEmptyState extends ProposalsStoreState {
  const ProposalsStoreEmptyState();
}

class ProposalsStoreSuccessState extends ProposalsStoreState {
  const ProposalsStoreSuccessState(this.proposals);

  final List<HarnessProposalEntity> proposals;
}
