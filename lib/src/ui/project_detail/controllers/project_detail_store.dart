import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/device_entity.dart';
import '../../../domain/dto/entities/project_detail_entity.dart';
import 'project_section_enum.dart';

class ProjectDetailStore extends ChangeNotifier
    implements ValueListenable<ProjectDetailStoreState> {
  StreamSubscription<Result<void>>? changesSubscription;
  StreamSubscription<List<String>>? openProjectsSubscription;
  StreamSubscription<List<String>>? lockedProjectsSubscription;

  ProjectDetailStoreState _state = ProjectDetailStoreState.initial();
  ProjectSectionEnum _section = ProjectSectionEnum.overview;

  Set<String> _expandedPaths = {};
  bool _isOpenInAgents = false;

  bool _isLocked = false;

  bool get isOpenInAgents => _isOpenInAgents;

  bool get isLocked => _isLocked;

  set isLocked(bool value) {
    _isLocked = value;
    notifyListeners();
  }

  set isOpenInAgents(bool value) {
    _isOpenInAgents = value;
    notifyListeners();
  }

  String _defaultDevice = '';
  List<DeviceEntity>? _devices;

  Set<String> get expandedPaths => _expandedPaths;

  set expandedPaths(Set<String> value) {
    _expandedPaths = value;
    notifyListeners();
  }

  String get defaultDevice => _defaultDevice;

  set defaultDevice(String value) {
    _defaultDevice = value;
    notifyListeners();
  }

  List<DeviceEntity>? get devices => _devices;

  set devices(List<DeviceEntity>? value) {
    _devices = value;
    notifyListeners();
  }

  ProjectSectionEnum get section => _section;

  set section(ProjectSectionEnum value) {
    _section = value;
    notifyListeners();
  }

  ProjectDetailStoreState get state => _state;

  set state(ProjectDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  ProjectDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    unawaited(openProjectsSubscription?.cancel());
    unawaited(lockedProjectsSubscription?.cancel());
    super.dispose();
  }
}

sealed class ProjectDetailStoreState {
  const ProjectDetailStoreState();

  factory ProjectDetailStoreState.initial() = ProjectDetailStoreInitialState;

  factory ProjectDetailStoreState.loading() = ProjectDetailStoreLoadingState;

  factory ProjectDetailStoreState.failure(Failure failure) =
      ProjectDetailStoreFailureState;

  factory ProjectDetailStoreState.success(ProjectDetailEntity detail) =
      ProjectDetailStoreSuccessState;

  factory ProjectDetailStoreState.empty() = ProjectDetailStoreEmptyState;
}

class ProjectDetailStoreInitialState extends ProjectDetailStoreState {
  const ProjectDetailStoreInitialState();
}

class ProjectDetailStoreLoadingState extends ProjectDetailStoreState {
  const ProjectDetailStoreLoadingState();
}

class ProjectDetailStoreFailureState extends ProjectDetailStoreState {
  const ProjectDetailStoreFailureState(this.failure);

  final Failure failure;
}

class ProjectDetailStoreSuccessState extends ProjectDetailStoreState {
  const ProjectDetailStoreSuccessState(this.detail);

  final ProjectDetailEntity detail;
}

class ProjectDetailStoreEmptyState extends ProjectDetailStoreState {
  const ProjectDetailStoreEmptyState();
}
