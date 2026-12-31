import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/device_entity.dart';
import '../../../domain/dto/entities/git_counts_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../../../domain/dto/entities/run_option_entity.dart';
import 'run_options_editor_store.dart';
import 'setup_steps_editor_store.dart';

/// One open project's card: its git counts load on their own, so a slow
/// repository never holds the other cards back.
class OpenProjectStore extends ChangeNotifier
    implements ValueListenable<OpenProjectGitState> {
  OpenProjectStore({required this.project});

  final ProjectIdentityEntity project;

  /// Shared by the menu button and the "x more" button.
  final menuController = MenuController();

  final moreMenuController = MenuController();

  final runMenuController = MenuController();

  final gitMenuController = MenuController();

  final runOptionsEditor = RunOptionsEditorStore();

  final setupStepsEditor = SetupStepsEditorStore();

  OpenProjectGitState _state = OpenProjectGitState.initial();
  List<RunOptionEntity>? _runOptions;
  String? _runDevice;
  List<DeviceEntity>? _devices;
  List<ProjectSessionEntity>? _conversations;
  int _secretCount = 0;
  DateTime? gitCheckedAt;

  OpenProjectGitState get state => _state;

  set state(OpenProjectGitState value) {
    _state = value;
    notifyListeners();
  }

  int get secretCount => _secretCount;

  set secretCount(int count) {
    _secretCount = count;
    notifyListeners();
  }

  /// For the menu; null while it loads.
  List<ProjectSessionEntity>? get conversations => _conversations;

  set conversations(List<ProjectSessionEntity>? value) {
    _conversations = value;
    notifyListeners();
  }

  /// Saved, for the More menu; null while they load.
  List<RunOptionEntity>? get runOptions => _runOptions;

  set runOptions(List<RunOptionEntity>? options) {
    _runOptions = options;
    notifyListeners();
  }

  String? get runDevice => _runDevice;

  set runDevice(String? device) {
    _runDevice = device;
    notifyListeners();
  }

  List<DeviceEntity>? get devices => _devices;

  set devices(List<DeviceEntity>? foundDevices) {
    _devices = foundDevices;
    notifyListeners();
  }

  /// Null when the project isn't a Flutter app.
  @override
  OpenProjectGitState get value => _state;

  @override
  void dispose() {
    runOptionsEditor.dispose();
    setupStepsEditor.dispose();
    super.dispose();
  }
}

sealed class OpenProjectGitState {
  const OpenProjectGitState();

  factory OpenProjectGitState.initial() = OpenProjectGitInitialState;

  factory OpenProjectGitState.loading() = OpenProjectGitLoadingState;

  factory OpenProjectGitState.failure(Failure failure) =
      OpenProjectGitFailureState;

  factory OpenProjectGitState.success(GitCountsEntity git) =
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

  final GitCountsEntity git;
}
