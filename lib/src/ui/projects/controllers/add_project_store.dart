import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AddProjectStore extends ChangeNotifier
    implements ValueListenable<AddProjectStoreState> {
  final pathController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  AddProjectStoreState _state = AddProjectStoreState.idle();

  AddProjectStoreState get state => _state;

  set state(AddProjectStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  AddProjectStoreState get value => _state;

  @override
  void dispose() {
    pathController.dispose();
    super.dispose();
  }
}

sealed class AddProjectStoreState {
  const AddProjectStoreState();

  factory AddProjectStoreState.idle() = AddProjectStoreIdleState;

  factory AddProjectStoreState.loading() = AddProjectStoreLoadingState;

  factory AddProjectStoreState.failure(Failure failure) =
      AddProjectStoreFailureState;

  factory AddProjectStoreState.success() = AddProjectStoreSuccessState;
}

class AddProjectStoreIdleState extends AddProjectStoreState {
  const AddProjectStoreIdleState();
}

class AddProjectStoreLoadingState extends AddProjectStoreState {
  const AddProjectStoreLoadingState();
}

class AddProjectStoreFailureState extends AddProjectStoreState {
  const AddProjectStoreFailureState(this.failure);

  final Failure failure;
}

class AddProjectStoreSuccessState extends AddProjectStoreState {
  const AddProjectStoreSuccessState();
}
