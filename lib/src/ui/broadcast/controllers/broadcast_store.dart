import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';

/// One message for several projects, sent to a chat of each or a new one.
class BroadcastStore extends ChangeNotifier
    implements ValueListenable<BroadcastStoreState> {
  final messageController = TextEditingController();

  BroadcastStoreState _state = BroadcastStoreState.initial();
  bool _isOpen = false;
  Set<String> _selection = {};
  Map<String, String> _targets = {};

  bool get isOpen => _isOpen;

  set isOpen(bool value) {
    _isOpen = value;
    notifyListeners();
  }

  /// The paths of the projects the message goes to.
  Set<String> get selection => _selection;

  set selection(Set<String> value) {
    _selection = value;
    notifyListeners();
  }

  /// The chat each project's message goes to, by project path; a project
  /// missing here gets a new chat.
  Map<String, String> get targets => _targets;

  set targets(Map<String, String> value) {
    _targets = value;
    notifyListeners();
  }

  BroadcastStoreState get state => _state;

  set state(BroadcastStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  BroadcastStoreState get value => _state;

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}

sealed class BroadcastStoreState {
  const BroadcastStoreState();

  factory BroadcastStoreState.initial() = BroadcastStoreInitialState;

  factory BroadcastStoreState.loading() = BroadcastStoreLoadingState;

  factory BroadcastStoreState.failure(Failure failure) =
      BroadcastStoreFailureState;

  factory BroadcastStoreState.empty() = BroadcastStoreEmptyState;

  factory BroadcastStoreState.success(List<ProjectIdentityEntity> projects) =
      BroadcastStoreSuccessState;
}

class BroadcastStoreInitialState extends BroadcastStoreState {
  const BroadcastStoreInitialState();
}

class BroadcastStoreLoadingState extends BroadcastStoreState {
  const BroadcastStoreLoadingState();
}

class BroadcastStoreFailureState extends BroadcastStoreState {
  const BroadcastStoreFailureState(this.failure);

  final Failure failure;
}

class BroadcastStoreEmptyState extends BroadcastStoreState {
  const BroadcastStoreEmptyState();
}

class BroadcastStoreSuccessState extends BroadcastStoreState {
  const BroadcastStoreSuccessState(this.projects);

  final List<ProjectIdentityEntity> projects;
}
