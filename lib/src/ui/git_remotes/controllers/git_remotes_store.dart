import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/git_remote_entity.dart';

class GitRemotesStore extends ChangeNotifier
    implements ValueListenable<GitRemotesStoreState> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final urlController = TextEditingController();

  GitRemotesStoreState _state = GitRemotesStoreState.initial();
  String _projectName = '';
  String _projectPath = '';
  String? _editingName;
  bool _isSubmitting = false;
  Failure? _failure;

  GitRemotesStoreState get state => _state;

  set state(GitRemotesStoreState newState) {
    _state = newState;
    notifyListeners();
  }

  String get projectName => _projectName;

  set projectName(String name) {
    _projectName = name;
    notifyListeners();
  }

  String get projectPath => _projectPath;

  set projectPath(String path) {
    _projectPath = path;
    notifyListeners();
  }

  /// The remote in [formKey]'s form, null while it adds one.
  String? get editingName => _editingName;

  set editingName(String? name) {
    _editingName = name;
    notifyListeners();
  }

  bool get isSubmitting => _isSubmitting;

  set isSubmitting(bool isNowSubmitting) {
    _isSubmitting = isNowSubmitting;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? newFailure) {
    _failure = newFailure;
    notifyListeners();
  }

  @override
  GitRemotesStoreState get value => _state;

  @override
  void dispose() {
    nameController.dispose();
    urlController.dispose();
    super.dispose();
  }
}

sealed class GitRemotesStoreState {
  const GitRemotesStoreState();

  factory GitRemotesStoreState.initial() = GitRemotesStoreInitialState;

  factory GitRemotesStoreState.loading() = GitRemotesStoreLoadingState;

  factory GitRemotesStoreState.empty() = GitRemotesStoreEmptyState;

  factory GitRemotesStoreState.success(List<GitRemoteEntity> remotes) =
      GitRemotesStoreSuccessState;

  factory GitRemotesStoreState.failure(Failure failure) =
      GitRemotesStoreFailureState;
}

class GitRemotesStoreInitialState extends GitRemotesStoreState {
  const GitRemotesStoreInitialState();
}

class GitRemotesStoreLoadingState extends GitRemotesStoreState {
  const GitRemotesStoreLoadingState();
}

class GitRemotesStoreEmptyState extends GitRemotesStoreState {
  const GitRemotesStoreEmptyState();
}

class GitRemotesStoreSuccessState extends GitRemotesStoreState {
  const GitRemotesStoreSuccessState(this.remotes);

  final List<GitRemoteEntity> remotes;
}

class GitRemotesStoreFailureState extends GitRemotesStoreState {
  const GitRemotesStoreFailureState(this.failure);

  final Failure failure;
}
