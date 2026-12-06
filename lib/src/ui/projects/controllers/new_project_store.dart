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

  NewProjectStoreState _state = NewProjectStoreState.loading();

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

  factory NewProjectStoreState.loading() = NewProjectStoreLoadingState;

  factory NewProjectStoreState.ready(
    HarnessTreeEntity tree, {
    Failure? failure,
  }) = NewProjectStoreReadyState;

  factory NewProjectStoreState.submitting(HarnessTreeEntity tree) =
      NewProjectStoreSubmittingState;

  factory NewProjectStoreState.created(String projectName) =
      NewProjectStoreCreatedState;
}

class NewProjectStoreLoadingState extends NewProjectStoreState {
  const NewProjectStoreLoadingState();
}

class NewProjectStoreReadyState extends NewProjectStoreState {
  const NewProjectStoreReadyState(this.tree, {this.failure});

  final HarnessTreeEntity tree;
  final Failure? failure;
}

class NewProjectStoreSubmittingState extends NewProjectStoreState {
  const NewProjectStoreSubmittingState(this.tree);

  final HarnessTreeEntity tree;
}

class NewProjectStoreCreatedState extends NewProjectStoreState {
  const NewProjectStoreCreatedState(this.projectName);

  final String projectName;
}
