import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_secrets_entity.dart';
import '../../../domain/dto/entities/secrets_transfer_entity.dart';
import 'secrets_action_enum.dart';

class SecretsStore extends ChangeNotifier
    implements ValueListenable<SecretsStoreState> {
  SecretsStoreState _state = SecretsStoreState.initial();
  List<ProjectIdentityEntity> _projects = const [];
  bool _isBulk = false;
  SecretsActionEnum? _runningAction;
  SecretsActionEnum? _lastAction;
  List<SecretsTransferEntity> _transfers = const [];
  Failure? _actionFailure;
  bool _isChecking = false;
  Map<String, List<String>>? _unsavedByProject;

  SecretsStoreState get state => _state;

  set state(SecretsStoreState storeState) {
    _state = storeState;
    notifyListeners();
  }

  @override
  SecretsStoreState get value => _state;

  List<ProjectIdentityEntity> get projects => _projects;

  set projects(List<ProjectIdentityEntity> openedProjects) {
    _projects = openedProjects;
    notifyListeners();
  }

  bool get isBulk => _isBulk;

  set isBulk(bool isOpenedForMany) {
    _isBulk = isOpenedForMany;
    notifyListeners();
  }

  SecretsActionEnum? get runningAction => _runningAction;

  set runningAction(SecretsActionEnum? action) {
    _runningAction = action;
    notifyListeners();
  }

  bool get isBusy => _runningAction != null || _isChecking;

  SecretsActionEnum? get lastAction => _lastAction;

  set lastAction(SecretsActionEnum? action) {
    _lastAction = action;
    notifyListeners();
  }

  List<SecretsTransferEntity> get transfers => _transfers;

  set transfers(List<SecretsTransferEntity> transferResults) {
    _transfers = transferResults;
    notifyListeners();
  }

  Failure? get actionFailure => _actionFailure;

  set actionFailure(Failure? failure) {
    _actionFailure = failure;
    notifyListeners();
  }

  bool get isChecking => _isChecking;

  set isChecking(bool isRunningCheck) {
    _isChecking = isRunningCheck;
    notifyListeners();
  }

  Map<String, List<String>>? get unsavedByProject => _unsavedByProject;

  set unsavedByProject(Map<String, List<String>>? unsavedPaths) {
    _unsavedByProject = unsavedPaths;
    notifyListeners();
  }
}

sealed class SecretsStoreState {
  const SecretsStoreState();

  factory SecretsStoreState.initial() = SecretsStoreInitialState;

  factory SecretsStoreState.loading() = SecretsStoreLoadingState;

  factory SecretsStoreState.success(List<ProjectSecretsEntity> secrets) =
      SecretsStoreSuccessState;

  factory SecretsStoreState.failure(Failure failure) = SecretsStoreFailureState;
}

class SecretsStoreInitialState extends SecretsStoreState {
  const SecretsStoreInitialState();
}

class SecretsStoreLoadingState extends SecretsStoreState {
  const SecretsStoreLoadingState();
}

class SecretsStoreSuccessState extends SecretsStoreState {
  const SecretsStoreSuccessState(this.secrets);

  final List<ProjectSecretsEntity> secrets;
}

class SecretsStoreFailureState extends SecretsStoreState {
  const SecretsStoreFailureState(this.failure);

  final Failure failure;
}
