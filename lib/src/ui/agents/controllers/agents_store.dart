import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/agents_overview_entity.dart';
import 'open_project_store.dart';

class AgentsStore extends ChangeNotifier
    implements ValueListenable<AgentsStoreState> {
  AgentsStoreState _state = AgentsStoreState.initial();
  StreamSubscription<void>? subscription;
  StreamSubscription<List<String>>? openProjectsSubscription;
  StreamSubscription<List<String>>? openGroupsSubscription;
  List<OpenProjectStore> _openProjects = const [];
  List<OpenProjectStore> _openGroups = const [];

  /// Kept on the page whether or not an agent runs in them, one store each.
  List<OpenProjectStore> get openProjects => _openProjects;

  /// The open projects, then the open groups.
  List<OpenProjectStore> get openCards => [..._openProjects, ..._openGroups];

  List<OpenProjectStore> get openGroups => _openGroups;

  set openGroups(List<OpenProjectStore> value) {
    for (final store in _openGroups) {
      if (value.contains(store) == false) {
        store.dispose();
      }
    }

    _openGroups = value;
    notifyListeners();
  }

  set openProjects(List<OpenProjectStore> value) {
    for (final store in _openProjects) {
      if (value.contains(store) == false) {
        store.dispose();
      }
    }

    _openProjects = value;
    notifyListeners();
  }

  AgentsStoreState get state => _state;

  set state(AgentsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  AgentsStoreState get value => _state;

  @override
  void dispose() {
    unawaited(subscription?.cancel());
    unawaited(openProjectsSubscription?.cancel());
    unawaited(openGroupsSubscription?.cancel());

    for (final store in _openGroups) {
      store.dispose();
    }

    for (final store in _openProjects) {
      store.dispose();
    }

    super.dispose();
  }
}

/// The live agents; the open projects' cards show whatever this is.
sealed class AgentsStoreState {
  const AgentsStoreState();

  factory AgentsStoreState.initial() = AgentsStoreInitialState;

  factory AgentsStoreState.loading() = AgentsStoreLoadingState;

  factory AgentsStoreState.failure(Failure failure) = AgentsStoreFailureState;

  factory AgentsStoreState.success(AgentsOverviewEntity overview) =
      AgentsStoreSuccessState;
}

class AgentsStoreInitialState extends AgentsStoreState {
  const AgentsStoreInitialState();
}

class AgentsStoreLoadingState extends AgentsStoreState {
  const AgentsStoreLoadingState();
}

class AgentsStoreFailureState extends AgentsStoreState {
  const AgentsStoreFailureState(this.failure);

  final Failure failure;
}

class AgentsStoreSuccessState extends AgentsStoreState {
  const AgentsStoreSuccessState(this.overview);

  final AgentsOverviewEntity overview;
}
