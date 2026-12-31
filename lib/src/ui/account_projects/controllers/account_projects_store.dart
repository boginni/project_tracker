import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/account_project_entity.dart';

class AccountProjectsStore extends ChangeNotifier
    implements ValueListenable<AccountProjectsStoreState> {
  AccountProjectsStoreState _state = AccountProjectsStoreState.initial();

  Set<String> _selectedNames = const {};
  bool _isSaving = false;
  bool _isCloning = false;
  bool _isAdding = false;
  Map<String, GitActionResultEntity> _cloneResults = const {};

  AccountProjectsStoreState get state => _state;

  set state(AccountProjectsStoreState newState) {
    _state = newState;
    notifyListeners();
  }

  Set<String> get selectedNames => _selectedNames;

  set selectedNames(Set<String> names) {
    _selectedNames = names;
    notifyListeners();
  }

  bool get isSaving => _isSaving;

  set isSaving(bool isNowSaving) {
    _isSaving = isNowSaving;
    notifyListeners();
  }

  bool get isCloning => _isCloning;

  set isCloning(bool isNowCloning) {
    _isCloning = isNowCloning;
    notifyListeners();
  }

  bool get isAdding => _isAdding;

  set isAdding(bool isNowAdding) {
    _isAdding = isNowAdding;
    notifyListeners();
  }

  Map<String, GitActionResultEntity> get cloneResults => _cloneResults;

  set cloneResults(Map<String, GitActionResultEntity> resultsByName) {
    _cloneResults = resultsByName;
    notifyListeners();
  }

  bool get isBusy => _isSaving || _isCloning || _isAdding;

  List<AccountProjectEntity> get projectsToAdd => switch (_state) {
    AccountProjectsStoreSuccessState(:final projects) => projects.where((
      project,
    ) {
      final isSelected = _selectedNames.contains(project.name);

      return isSelected && project.canBeAdded;
    }).toList(),
    _ => const [],
  };

  @override
  AccountProjectsStoreState get value => _state;
}

sealed class AccountProjectsStoreState {
  const AccountProjectsStoreState();

  factory AccountProjectsStoreState.initial() =
      AccountProjectsStoreInitialState;

  factory AccountProjectsStoreState.loading() =
      AccountProjectsStoreLoadingState;

  factory AccountProjectsStoreState.empty() = AccountProjectsStoreEmptyState;

  factory AccountProjectsStoreState.success(
    List<AccountProjectEntity> projects,
  ) = AccountProjectsStoreSuccessState;

  factory AccountProjectsStoreState.failure(Failure failure) =
      AccountProjectsStoreFailureState;
}

class AccountProjectsStoreInitialState extends AccountProjectsStoreState {
  const AccountProjectsStoreInitialState();
}

class AccountProjectsStoreLoadingState extends AccountProjectsStoreState {
  const AccountProjectsStoreLoadingState();
}

class AccountProjectsStoreEmptyState extends AccountProjectsStoreState {
  const AccountProjectsStoreEmptyState();
}

class AccountProjectsStoreSuccessState extends AccountProjectsStoreState {
  const AccountProjectsStoreSuccessState(this.projects);

  final List<AccountProjectEntity> projects;
}

class AccountProjectsStoreFailureState extends AccountProjectsStoreState {
  const AccountProjectsStoreFailureState(this.failure);

  final Failure failure;
}
