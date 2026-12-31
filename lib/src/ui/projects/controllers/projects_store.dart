import 'dart:async';

import 'package:custom_go_router/custom_go_router.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/clone_progress_entity.dart';
import '../../../domain/dto/entities/device_entity.dart';
import '../../../domain/dto/entities/project_overview_entity.dart';

class ProjectsStore extends ChangeNotifier
    implements ValueListenable<ProjectsStoreState> {
  StreamSubscription<Result<List<ProjectOverviewEntity>>>? pollSubscription;
  StreamSubscription<List<String>>? lockedProjectsSubscription;

  final Map<String, AppRoute> detailRoutes = {};

  ProjectsStoreState _state = ProjectsStoreState.initial();
  String? _currentProject;
  String? _currentGroup;
  Set<String> _collapsedSections = {};
  Set<String> _selection = {};
  bool _isBusy = false;
  List<GitActionResultEntity> _gitResults = [];
  CloneProgressEntity? _cloneProgress;
  Failure? _cloneFailure;
  String _defaultDevice = '';
  List<DeviceEntity>? _devices;
  bool _showsOnlyOpenSessions = false;
  Set<String> _lockedNames = {};

  /// Can't be selected, so no bulk action reaches them.
  Set<String> get lockedNames => _lockedNames;

  set lockedNames(Set<String> value) {
    _lockedNames = value;
    notifyListeners();
  }

  bool get showsOnlyOpenSessions => _showsOnlyOpenSessions;

  set showsOnlyOpenSessions(bool value) {
    _showsOnlyOpenSessions = value;
    notifyListeners();
  }

  /// A group shown in the side panel instead of a project.
  String? get currentGroup => _currentGroup;

  set currentGroup(String? value) {
    _currentGroup = value;
    notifyListeners();
  }

  /// The key of [detailRoutes] shown in the side panel.
  String? get currentDetailKey => switch (_currentGroup) {
    final group? => groupDetailKeyOf(group),
    null => _currentProject,
  };

  static String groupDetailKeyOf(String groupId) => 'group:$groupId';

  /// Section titles whose projects are hidden.
  Set<String> get collapsedSections => _collapsedSections;

  set collapsedSections(Set<String> value) {
    _collapsedSections = value;
    notifyListeners();
  }

  String? get currentProject => _currentProject;

  set currentProject(String? value) {
    _currentProject = value;
    notifyListeners();
  }

  Set<String> get selection => _selection;

  set selection(Set<String> value) {
    _selection = value;
    notifyListeners();
  }

  bool get isBusy => _isBusy;

  set isBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  List<GitActionResultEntity> get gitResults => _gitResults;

  set gitResults(List<GitActionResultEntity> value) {
    _gitResults = value;
    notifyListeners();
  }

  /// Null when no clone is running, unless it found nothing to clone.
  CloneProgressEntity? get cloneProgress => _cloneProgress;

  set cloneProgress(CloneProgressEntity? value) {
    _cloneProgress = value;
    notifyListeners();
  }

  /// Why the last clone stopped before going through the projects.
  Failure? get cloneFailure => _cloneFailure;

  set cloneFailure(Failure? value) {
    _cloneFailure = value;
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

  List<GitRepositoryEntity> get selectedRepositories => switch (_state) {
    ProjectsStoreSuccessState(:final projects) => [
      for (final overview in projects)
        if (_selection.contains(overview.project.name))
          GitRepositoryEntity(
            name: overview.project.name,
            path: overview.project.path,
          ),
    ],
    _ => const [],
  };

  ProjectsStoreState get state => _state;

  set state(ProjectsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  ProjectsStoreState get value => _state;

  @override
  void dispose() {
    unawaited(pollSubscription?.cancel());
    unawaited(lockedProjectsSubscription?.cancel());
    super.dispose();
  }
}

sealed class ProjectsStoreState {
  const ProjectsStoreState();

  factory ProjectsStoreState.initial() = ProjectsStoreInitialState;

  factory ProjectsStoreState.loading() = ProjectsStoreLoadingState;

  factory ProjectsStoreState.failure(Failure failure) =
      ProjectsStoreFailureState;

  factory ProjectsStoreState.empty() = ProjectsStoreEmptyState;

  factory ProjectsStoreState.success(List<ProjectOverviewEntity> projects) =
      ProjectsStoreSuccessState;
}

class ProjectsStoreInitialState extends ProjectsStoreState {
  const ProjectsStoreInitialState();
}

class ProjectsStoreLoadingState extends ProjectsStoreState {
  const ProjectsStoreLoadingState();
}

class ProjectsStoreFailureState extends ProjectsStoreState {
  const ProjectsStoreFailureState(this.failure);

  final Failure failure;
}

class ProjectsStoreEmptyState extends ProjectsStoreState {
  const ProjectsStoreEmptyState();
}

class ProjectsStoreSuccessState extends ProjectsStoreState {
  const ProjectsStoreSuccessState(this.projects);

  final List<ProjectOverviewEntity> projects;
}
