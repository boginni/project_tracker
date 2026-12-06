import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class CommitStore extends ChangeNotifier
    implements ValueListenable<CommitStoreState> {
  final messageController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  CommitStoreState _state = CommitStoreState.idle();

  CommitStoreState get state => _state;

  set state(CommitStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  CommitStoreState get value => _state;

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}

sealed class CommitStoreState {
  const CommitStoreState();

  factory CommitStoreState.idle() = CommitStoreIdleState;

  factory CommitStoreState.committing() = CommitStoreCommittingState;

  factory CommitStoreState.failure(Failure failure) = CommitStoreFailureState;
}

class CommitStoreIdleState extends CommitStoreState {
  const CommitStoreIdleState();
}

class CommitStoreCommittingState extends CommitStoreState {
  const CommitStoreCommittingState();
}

class CommitStoreFailureState extends CommitStoreState {
  const CommitStoreFailureState(this.failure);

  final Failure failure;
}
