import 'dart:async';

import 'package:feature_git/feature_git.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/git_counts_entity.dart';
import '../../../domain/dto/entities/project_group_detail_entity.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import 'group_detail_store.dart';

class GroupDetailController {
  const GroupDetailController(
    this.projectRepository,
    this.gitRepository,
    this.settings, {
    required this.id,
    required this.store,
  });

  final ProjectRepository projectRepository;
  final GitOperationsRepository gitRepository;
  final Settings settings;
  final String? id;
  final GroupDetailStore store;

  Future<void> init() async {
    if (store.state is GroupDetailStoreInitialState) {
      await refresh();
    }
  }

  Future<void> refresh() async {
    final id = this.id;

    if (id == null || id.isEmpty) {
      store.state = GroupDetailStoreState.empty();
      return;
    }

    store.state = GroupDetailStoreState.loading();

    final result = await projectRepository.getGroupDetail(id);

    if (result.isFailure) {
      store.state = GroupDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final detail = result.success;

    if (detail == null) {
      store.state = GroupDetailStoreState.empty();
      return;
    }

    store.state = GroupDetailStoreState.success(detail);
    await loadCounts(detail);
  }

  Future<void> loadCounts(ProjectGroupDetailEntity detail) async {
    store.countsByPath = null;

    final result = await gitRepository.getUnpushedCommits([
      for (final member in detail.members)
        GitRepositoryEntity(name: member.name, path: member.path),
    ]);

    if (result.isFailure) {
      store.countsByPath = const {};
      result.failure.throwError();
    }

    store.countsByPath = {
      for (final git in result.success)
        git.repository.path: GitCountsEntity.of(git),
    };
  }

  void startWatching() {
    store.openGroupsSubscription ??= settings
        .watch(ProjectTrackerSettings.openGroups)
        .listen((ids) => store.isOpenInAgents = ids.contains(id));
  }

  void stopWatching() {
    unawaited(store.openGroupsSubscription?.cancel());
    store.openGroupsSubscription = null;
  }

  void toggleOpenInAgents() {
    final id = this.id;

    if (id == null || id.isEmpty) {
      return;
    }

    final ids = settings.get(ProjectTrackerSettings.openGroups);

    settings.set(
      ProjectTrackerSettings.openGroups,
      ids.contains(id)
          ? [
              for (final openId in ids)
                if (openId != id) openId,
            ]
          : [...ids, id],
    );
  }
}
