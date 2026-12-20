import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';

/// One open project's card: its git counts load on their own, so a slow
/// repository never holds the other cards back.
class OpenProjectStore extends ChangeNotifier
    implements ValueListenable<OpenProjectGitState> {
  OpenProjectStore({required this.project});

  final ProjectIdentityEntity project;

  /// Shared by the menu button and the "x more" button.
  final menuController = MenuController();

  OpenProjectGitState _state = OpenProjectGitState.initial();
  List<ProjectSessionEntity>? _conversations;
  DateTime? gitCheckedAt;

  OpenProjectGitState get state => _state;

  set state(OpenProjectGitState value) {
    _state = value;
    notifyListeners();
  }

  /// For the menu; null while it loads.
  List<ProjectSessionEntity>? get conversations => _conversations;

  set conversations(List<ProjectSessionEntity>? value) {
    _conversations = value;
    notifyListeners();
  }

  @override
  OpenProjectGitState get value => _state;
}

sealed class OpenProjectGitState {
  const OpenProjectGitState();

  factory OpenProjectGitState.initial() = OpenProjectGitInitialState;

  factory OpenProjectGitState.loading() = OpenProjectGitLoadingState;

  factory OpenProjectGitState.failure(Failure failure) =
      OpenProjectGitFailureState;

  factory OpenProjectGitState.success(UnpushedCommitsEntity git) =
      OpenProjectGitSuccessState;
}

class OpenProjectGitInitialState extends OpenProjectGitState {
  const OpenProjectGitInitialState();
}

class OpenProjectGitLoadingState extends OpenProjectGitState {
  const OpenProjectGitLoadingState();
}

class OpenProjectGitFailureState extends OpenProjectGitState {
  const OpenProjectGitFailureState(this.failure);

  final Failure failure;
}

class OpenProjectGitSuccessState extends OpenProjectGitState {
  const OpenProjectGitSuccessState(this.git);

  final UnpushedCommitsEntity git;
}
