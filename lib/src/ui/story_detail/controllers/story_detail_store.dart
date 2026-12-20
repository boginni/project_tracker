import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/story_detail_entity.dart';

class StoryDetailStore extends ChangeNotifier
    implements ValueListenable<StoryDetailStoreState> {
  StoryDetailStoreState _state = StoryDetailStoreState.initial();
  bool _isWorking = false;
  bool _isBriefExpanded = false;
  String? _answeringTaskId;

  final messageController = TextEditingController();
  final answerController = TextEditingController();
  StreamSubscription<Result<void>>? changesSubscription;

  StoryDetailStoreState get state => _state;

  bool get isWorking => _isWorking;

  bool get isBriefExpanded => _isBriefExpanded;

  String? get answeringTaskId => _answeringTaskId;

  set state(StoryDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  set isWorking(bool value) {
    _isWorking = value;
    notifyListeners();
  }

  set isBriefExpanded(bool value) {
    _isBriefExpanded = value;
    notifyListeners();
  }

  set answeringTaskId(String? value) {
    _answeringTaskId = value;
    notifyListeners();
  }

  @override
  StoryDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    messageController.dispose();
    answerController.dispose();
    super.dispose();
  }
}

sealed class StoryDetailStoreState {
  const StoryDetailStoreState();

  factory StoryDetailStoreState.initial() = StoryDetailStoreInitialState;

  factory StoryDetailStoreState.loading() = StoryDetailStoreLoadingState;

  factory StoryDetailStoreState.failure(Failure failure) =
      StoryDetailStoreFailureState;

  factory StoryDetailStoreState.success(StoryDetailEntity detail) =
      StoryDetailStoreSuccessState;
}

class StoryDetailStoreInitialState extends StoryDetailStoreState {
  const StoryDetailStoreInitialState();
}

class StoryDetailStoreLoadingState extends StoryDetailStoreState {
  const StoryDetailStoreLoadingState();
}

class StoryDetailStoreFailureState extends StoryDetailStoreState {
  const StoryDetailStoreFailureState(this.failure);

  final Failure failure;
}

class StoryDetailStoreSuccessState extends StoryDetailStoreState {
  const StoryDetailStoreSuccessState(this.detail);

  final StoryDetailEntity detail;
}
