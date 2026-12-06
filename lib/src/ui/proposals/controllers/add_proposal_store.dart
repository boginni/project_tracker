import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AddProposalStore extends ChangeNotifier
    implements ValueListenable<AddProposalStoreState> {
  final pathController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  AddProposalStoreState _state = AddProposalStoreState.idle();

  AddProposalStoreState get state => _state;

  set state(AddProposalStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  AddProposalStoreState get value => _state;

  @override
  void dispose() {
    pathController.dispose();
    super.dispose();
  }
}

sealed class AddProposalStoreState {
  const AddProposalStoreState();

  factory AddProposalStoreState.idle() = AddProposalStoreIdleState;

  factory AddProposalStoreState.submitting() = AddProposalStoreSubmittingState;

  factory AddProposalStoreState.failure(Failure failure) =
      AddProposalStoreFailureState;

  factory AddProposalStoreState.added(String id) = AddProposalStoreAddedState;
}

class AddProposalStoreIdleState extends AddProposalStoreState {
  const AddProposalStoreIdleState();
}

class AddProposalStoreSubmittingState extends AddProposalStoreState {
  const AddProposalStoreSubmittingState();
}

class AddProposalStoreFailureState extends AddProposalStoreState {
  const AddProposalStoreFailureState(this.failure);

  final Failure failure;
}

class AddProposalStoreAddedState extends AddProposalStoreState {
  const AddProposalStoreAddedState(this.id);

  final String id;
}
