import '../../../domain/dto/entities/sync_candidate_entity.dart';
import '../../../domain/dto/entities/sync_target_entity.dart';
import '../../../domain/dto/enums/sync_mode_enum.dart';
import '../../../domain/dto/enums/sync_target_kind_enum.dart';
import '../../../domain/dto/params/start_sync_params_entity.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/sync_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'new_sync_store.dart';

class NewSyncController {
  final SyncRepository repository;
  final DesktopRepository desktopRepository;
  final NewSyncStore store;
  final TerminalController terminalController;

  const NewSyncController(
    this.repository,
    this.desktopRepository, {
    required this.store,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is NewSyncStoreInitialState) {
      store.state = NewSyncStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = NewSyncStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getCandidates();

    if (result.isFailure) {
      store.state = NewSyncStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = NewSyncStoreState.success(result.success);
  }

  Future<void> setMode(SyncModeEnum mode) async {
    store.mode = mode;
    await updatePlan();
  }

  Future<void> toggleProject(String name) async {
    final selection = {...store.selection};

    if (selection.remove(name) == false) {
      selection.add(name);
    }

    store.selection = selection;
    await updatePlan();
  }

  Future<void> toggleGroup(String? groupId) async {
    if (store.state case NewSyncStoreSuccessState(:final candidates)) {
      final members = {
        for (final candidate in candidates)
          if (candidate.groupId == groupId) candidate.project.name,
      };

      store.selection = store.selection.containsAll(members)
          ? store.selection.difference(members)
          : {...store.selection, ...members};
      await updatePlan();
    }
  }

  Future<void> toggleGroupAsOne(String groupId) async {
    final groups = {...store.groupsAsOne};

    if (groups.remove(groupId) == false) {
      groups.add(groupId);
    }

    store.groupsAsOne = groups;
    await updatePlan();
  }

  static List<SyncTargetEntity> targetsOf(
    List<SyncCandidateEntity> candidates, {
    required Set<String> selection,
    required Set<String> groupsAsOne,
  }) {
    final selected = candidates
        .where((candidate) => selection.contains(candidate.project.name))
        .toList();
    final groupIds = {
      for (final candidate in selected)
        if (candidate.groupId case final groupId?
            when groupsAsOne.contains(groupId))
          groupId,
    };

    return [
      for (final groupId in groupIds)
        SyncTargetEntity(
          kind: SyncTargetKindEnum.group,
          id: groupId,
          projects: [
            for (final candidate in selected)
              if (candidate.groupId == groupId) candidate.project.name,
          ],
        ),

      for (final candidate in selected)
        if (groupIds.contains(candidate.groupId) == false)
          SyncTargetEntity(
            kind: SyncTargetKindEnum.project,
            id: candidate.project.name,
            projects: [candidate.project.name],
          ),
    ];
  }

  static int estimateMinutes(
    SyncTargetEntity target,
    List<SyncCandidateEntity> candidates,
    SyncModeEnum mode,
  ) {
    return candidates
        .where((candidate) => target.projects.contains(candidate.project.name))
        .fold(
          0,
          (total, candidate) =>
              total +
              SyncCandidateEntity.estimateMinutes(candidate.sourceLines, mode),
        );
  }

  Future<void> updatePlan() async {
    if (store.state case NewSyncStoreSuccessState(:final candidates)) {
      final mode = store.mode;
      final targets = targetsOf(
        candidates,
        selection: store.selection,
        groupsAsOne: store.groupsAsOne,
      );

      if (targets.isEmpty) {
        store.plan = null;
        return;
      }

      final result = await repository.planSync(
        StartSyncParamsEntity(mode: mode, targets: targets),
      );
      final isStillTheSameChoice =
          mode == store.mode &&
          _sameTargets(
            targets,
            targetsOf(
              candidates,
              selection: store.selection,
              groupsAsOne: store.groupsAsOne,
            ),
          );

      if (isStillTheSameChoice == false) {
        return;
      }

      if (result.isFailure) {
        store.plan = null;
        result.failure.throwError();
      }

      store.plan = result.success;
    }
  }

  static bool _sameTargets(
    List<SyncTargetEntity> targets,
    List<SyncTargetEntity> otherTargets,
  ) {
    String key(List<SyncTargetEntity> targets) => [
      for (final target in targets)
        '${target.kind.name}:${target.id}:${target.projects.join(',')}',
    ].join('|');

    return key(targets) == key(otherTargets);
  }

  void toggleAgentExpanded(String targetId) {
    final expanded = {...store.expandedAgents};

    if (expanded.remove(targetId) == false) {
      expanded.add(targetId);
    }

    store.expandedAgents = expanded;
  }

  void toggleProcedureExpanded() {
    store.isProcedureExpanded = !store.isProcedureExpanded;
  }

  Future<void> openFile(String path) async {
    final result = await desktopRepository.openFile(path);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> start({required String title}) async {
    if (store.state case NewSyncStoreSuccessState(:final candidates)) {
      final targets = targetsOf(
        candidates,
        selection: store.selection,
        groupsAsOne: store.groupsAsOne,
      );

      if (targets.isEmpty || store.isStarting) {
        return;
      }

      store.isStarting = true;

      final result = await repository.startSync(
        StartSyncParamsEntity(mode: store.mode, targets: targets),
      );

      if (result.isFailure) {
        store.isStarting = false;
        result.failure.throwError();
      }

      final detail = result.success;

      for (final agent in detail.agents) {
        await terminalController.openClaude(
          title: '${agent.target.id} · $title',
          workingDirectory: agent.workingDirectory,
          addDirectories: agent.addDirectories,
          prompt: agent.prompt,
          sessionId: agent.sessionId,
        );
      }

      store.isStarting = false;
      store.startedSyncId = detail.sync.id;
    }
  }
}
