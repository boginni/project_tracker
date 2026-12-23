import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/params/set_project_parent_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/dto/entities/harness_preview_request_entity.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/harness_preview_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/repositories/project_run_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'project_detail_store.dart';
import 'project_section_enum.dart';

class ProjectDetailController {
  final ProjectRepository repository;
  final TrackerWatchRepository watchRepository;
  final DesktopRepository desktopRepository;
  final ProjectRunRepository runRepository;
  final HarnessPreviewRepository previewRepository;
  final Settings settings;
  final String? name;
  final ProjectDetailStore store;
  final TerminalController terminalController;

  const ProjectDetailController(
    this.repository,
    this.watchRepository,
    this.desktopRepository,
    this.runRepository,
    this.previewRepository,
    this.settings, {
    required this.name,
    required this.store,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is ProjectDetailStoreInitialState) {
      store.state = ProjectDetailStoreState.loading();
      await loadDefaultDevice();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = ProjectDetailStoreState.loading();
    await refresh();
  }

  void startWatchingChanges() {
    store.changesSubscription ??= watchRepository.watchChanges().listen(
      onChanges,
    );
    store.openProjectsSubscription ??= settings
        .watch(ProjectTrackerSettings.openProjects)
        .listen((names) => store.isOpenInAgents = names.contains(name));
    store.lockedProjectsSubscription ??= settings
        .watch(ProjectTrackerSettings.lockedProjects)
        .listen((names) => store.isLocked = names.contains(name));
  }

  void stopWatchingChanges() {
    unawaited(store.changesSubscription?.cancel());
    unawaited(store.openProjectsSubscription?.cancel());
    unawaited(store.lockedProjectsSubscription?.cancel());
    store
      ..changesSubscription = null
      ..openProjectsSubscription = null
      ..lockedProjectsSubscription = null;
  }

  void toggleLocked() {
    final name = this.name;

    if (name == null || name.isEmpty) {
      return;
    }

    final names = settings.get(ProjectTrackerSettings.lockedProjects);

    settings.set(
      ProjectTrackerSettings.lockedProjects,
      names.contains(name)
          ? [
              for (final lockedName in names)
                if (lockedName != name) lockedName,
            ]
          : [...names, name],
    );
  }

  void toggleOpenInAgents() {
    final name = this.name;

    if (name == null || name.isEmpty) {
      return;
    }

    final names = settings.get(ProjectTrackerSettings.openProjects);

    settings.set(
      ProjectTrackerSettings.openProjects,
      names.contains(name)
          ? [
              for (final openName in names)
                if (openName != name) openName,
            ]
          : [...names, name],
    );
  }

  void onChanges(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }

    unawaited(refresh());
  }

  Future<void> refresh() async {
    if (store.state is ProjectDetailStoreEmptyState) {
      return;
    }

    final name = this.name;

    if (name == null || name.isEmpty) {
      final failure = ProjectNotFoundFailure('', StackTrace.current);

      store.state = ProjectDetailStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getProjectDetail(name);

    if (result.isFailure) {
      store.state = ProjectDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = ProjectDetailStoreState.success(result.success);
  }

  void selectSection(ProjectSectionEnum section) {
    store.section = section;
  }

  void togglePath(String path) {
    final expanded = {...store.expandedPaths};

    if (expanded.remove(path) == false) {
      expanded.add(path);
    }

    store.expandedPaths = expanded;
  }

  Future<void> loadDefaultDevice() async {
    final result = await runRepository.getSettings();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.defaultDevice = result.success.defaultDevice;
  }

  Future<void> loadDevices() async {
    store.devices = null;
    final result = await runRepository.getDevices();

    if (result.isFailure) {
      store.devices = [];
      result.failure.throwError();
    }

    store.devices = result.success;
  }

  Future<void> setRunDevice(String? device) async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await runRepository.setProjectDevice(name, device);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await refresh();
  }

  Future<void> run({required String title}) async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await runRepository.runTargets([name]);

    if (result.isFailure) {
      result.failure.throwError();
    }

    for (final target in result.success) {
      await terminalController.openSession(
        title: '${target.projectName} · $title (${target.device})',
        workingDirectory: target.path,
        initialCommand: target.command,
        isFlutterRun: true,
      );
    }
  }

  Future<void> requestPreview({required String title}) async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await previewRepository.requestPreview(name);

    if (result.isFailure) {
      result.failure.throwError();
    }

    final request = result.success;

    await terminalController.openAgentTerminal(
      title: '$name · $title',
      workingDirectory: request.projectPath,
      prompt: previewPrompt(request),
    );
    await refresh();
  }

  Future<void> applyPreview() async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await previewRepository.applyPreview(name);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await refresh();
  }

  Future<void> discardPreview() async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await previewRepository.discardPreview(name);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await refresh();
  }

  static String previewPrompt(HarnessPreviewRequestEntity request) {
    final group = request.groupClaudeMdPath;

    return 'Prepare a harness update preview for this project; do not '
        "change any of this project's files. Its base is the template at "
        '${request.baseDirectory} (its CLAUDE.md and .claude/)'
        '${group == null ? '' : ' plus the group layer $group'}. Merge them '
        "into this project's harness as its maintainer would: general rules "
        'come from the base, what is specific to this project stays, and '
        'template placeholders never land here. Write every harness file you '
        'would change, complete, under ${request.previewDirectory} at the '
        'same relative path (CLAUDE.md, .claude/skills/x/SKILL.md…); leave '
        'out files that would not change. Then overwrite '
        '${request.statusFilePath} with {"status": "done", "summary": "<what '
        'changes and why, and any conflict you resolved>", "updatedAt": '
        '"<ISO 8601 now>"}, or "failed" with the reason. Keep your messages '
        'short. Never commit.';
  }

  Future<void> openTerminal({required String title}) async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      await terminalController.openSession(
        title: '${detail.project.name} · $title',
        workingDirectory: detail.project.path,
      );
    }
  }

  Future<void> openChat({required String title}) async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      await terminalController.openChat(
        title: '${detail.project.name} · $title',
        workingDirectory: detail.project.path,
      );
    }
  }

  Future<void> openAgentTerminal({required String title}) async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      await terminalController.openAgentTerminal(
        title: '${detail.project.name} · $title',
        workingDirectory: detail.project.path,
      );
    }
  }

  Future<void> setParent({String? setupId, String? groupId}) async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await repository.setProjectParent(
      SetProjectParentParamsEntity(
        projectName: name,
        setupId: setupId,
        groupId: groupId,
      ),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    await refresh();
  }

  Future<void> openFile(String path) async {
    final result = await desktopRepository.openFile(path);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> openInAndroidStudio() async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      final result = await desktopRepository.openInAndroidStudio(
        detail.project.path,
      );

      if (result.isFailure) {
        result.failure.throwError();
      }
    }
  }

  Future<void> openInFiles() async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      final result = await desktopRepository.openInFiles(detail.project.path);

      if (result.isFailure) {
        result.failure.throwError();
      }
    }
  }

  Future<void> openInTerminalApp() async {
    if (store.state case ProjectDetailStoreSuccessState(:final detail)) {
      final result = await desktopRepository.openInTerminal(
        detail.project.path,
      );

      if (result.isFailure) {
        result.failure.throwError();
      }
    }
  }

  Future<void> removeProject() async {
    final name = this.name;

    if (name == null) {
      return;
    }

    final result = await repository.removeProject(name);

    if (result.isFailure) {
      store.state = ProjectDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = ProjectDetailStoreState.empty();
  }
}
