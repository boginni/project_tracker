import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_tree_entity.dart';

class NewProjectStore extends ChangeNotifier
    implements ValueListenable<NewProjectStoreState> {
  final nameController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String? _parent;

  String? get parent => _parent;

  set parent(String? value) {
    _parent = value;
    notifyListeners();
  }

  NewProjectStoreState _state = NewProjectStoreState.initial();

  NewProjectStoreState get state => _state;

  set state(NewProjectStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  NewProjectStoreState get value => _state;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }
}

sealed class NewProjectStoreState {
  const NewProjectStoreState();

  factory NewProjectStoreState.initial() = NewProjectStoreInitialState;

  factory NewProjectStoreState.loading() = NewProjectStoreLoadingState;

  factory NewProjectStoreState.failure(Failure failure) =
      NewProjectStoreFailureState;

  factory NewProjectStoreState.success(
    HarnessTreeEntity tree, {
    bool isSubmitting,
    Failure? submitFailure,
    String? createdProjectName,
  }) = NewProjectStoreSuccessState;
}

class NewProjectStoreInitialState extends NewProjectStoreState {
  const NewProjectStoreInitialState();
}

class NewProjectStoreLoadingState extends NewProjectStoreState {
  const NewProjectStoreLoadingState();
}

class NewProjectStoreFailureState extends NewProjectStoreState {
  const NewProjectStoreFailureState(this.failure);

  final Failure failure;
}

class NewProjectStoreSuccessState extends NewProjectStoreState {
  const NewProjectStoreSuccessState(
    this.tree, {
    this.isSubmitting = false,
    this.submitFailure,
    this.createdProjectName,
  });

  final HarnessTreeEntity tree;
  final bool isSubmitting;
  final Failure? submitFailure;
  final String? createdProjectName;
}
