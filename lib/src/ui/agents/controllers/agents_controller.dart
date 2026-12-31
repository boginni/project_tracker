import 'package:app_terminal/app_terminal.dart';
import '../../../domain/repositories/secrets_repository.dart';
import '../../secrets/controllers/secrets_controller.dart';
import 'dart:async';

import '../../git_remotes/controllers/git_remotes_controller.dart';
import '../../../domain/repositories/project_install_repository.dart';
import '../../../domain/repositories/desktop_repository.dart';
import 'open_in_target_enum.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/git_counts_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../../../domain/repositories/agent_repository.dart';
import '../../../domain/dto/entities/run_option_entity.dart';
import '../../../domain/repositories/project_activity_repository.dart';
import '../../../domain/repositories/project_run_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'agents_store.dart';
import 'open_project_git_controller.dart';
import 'open_project_store.dart';
import 'project_setup_controller.dart';
import 'run_options_editor_controller.dart';

class AgentsController {
  final AgentRepository repository;
  final ProjectRepository projectRepository;
  final ProjectActivityRepository activityRepository;
  final GitOperationsRepository gitRepository;
  final ProjectRunRepository runRepository;
  final DesktopRepository desktopRepository;
  final ProjectInstallRepository installRepository;
  final SecretsRepository secretsRepository;
  final Settings settings;
  final AgentsStore store;
  final TerminalController terminalController;
  final GitRemotesController gitRemotesController;
  final OpenProjectGitController gitController;
  final ProjectSetupController setupController;
  final SecretsController secretsController;

  /// How old a card's git counts may get before the next poll reads them again.
  final Duration gitRefreshInterval;

  const AgentsController(
    this.repository,
    this.projectRepository,
    this.activityRepository,
    this.gitRepository,
    this.runRepository,
    this.desktopRepository,
    this.installRepository,
    this.secretsRepository,
    this.settings, {
    required this.store,
    required this.terminalController,
    required this.gitRemotesController,
    required this.gitController,
    required this.setupController,
    required this.secretsController,
    this.gitRefreshInterval = const Duration(seconds: 30),
  });

  void init() {
    store.openProjectsSubscription ??= settings
        .watch(ProjectTrackerSettings.openProjects)
        .listen(loadOpenProjects);
    store.openGroupsSubscription ??= settings
        .watch(ProjectTrackerSettings.openGroups)
        .listen(loadOpenGroups);

    if (store.subscription != null) {
      return;
    }

    store.state = AgentsStoreState.loading();
    store.subscription = repository.watchOverview().listen((result) {
      if (result.isFailure) {
        store.state = AgentsStoreState.failure(result.failure);
        result.failure.throwError();
      }

      store.state = AgentsStoreState.success(result.success);
      refreshGit();
    });
  }

  Future<void> retry() async {
    await store.subscription?.cancel();
    store.subscription = null;
    init();
  }

  /// A terminal runs Claude inside its shell, so it is the session's parent; a
  /// chat is the Claude process itself.
  String? dockIdOf(AgentEntity agent) {
    final parentPid = agent.session.parentPid;

    return terminalController.store.sessions
            .where((session) => session.process.pid == parentPid)
            .firstOrNull
            ?.id ??
        terminalController.store.tabs
            .where((chat) => chat.connection?.pid == agent.session.pid)
            .firstOrNull
            ?.id;
  }

  List<AgentChatStore> get broadcastChats => [
    for (final chat in terminalController.store.tabs)
      if (chat.isFromBroadcast && chat.isClosed == false) chat,
  ];

  void openInPanel(String dockId) {
    terminalController.showSession(dockId);
  }

  /// Keeps the cards already built, so their counts and menus survive.
  Future<void> loadOpenProjects(List<String> names) async {
    if (names.isEmpty) {
      store.openProjects = const [];
      return;
    }

    final result = await projectRepository.getProjectIdentities();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.openProjects = [
      for (final name in names)
        if (result.success.where((project) => project.name == name).firstOrNull
            case final project?)
          store.openProjects
                  .where((card) => card.project.path == project.path)
                  .firstOrNull ??
              OpenProjectStore(project: project),
    ];
    refreshGit();
  }

  /// Keeps the cards already built, like [loadOpenProjects].
  Future<void> loadOpenGroups(List<String> ids) async {
    if (ids.isEmpty) {
      store.openGroups = const [];
      return;
    }

    final result = await projectRepository.getGroupIdentities();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.openGroups = [
      for (final id in ids)
        if (result.success
                .where((group) => group.path.endsWith('/groups/$id'))
                .firstOrNull
            case final group?)
          store.openGroups
                  .where((card) => card.project.path == group.path)
                  .firstOrNull ??
              OpenProjectStore(project: group),
    ];
    refreshGit();
  }

  /// Each card on its own, at the same time.
  void refreshGit() {
    final now = DateTime.now();

    for (final card in store.openCards) {
      final checkedAt = card.gitCheckedAt;

      if (checkedAt == null ||
          now.difference(checkedAt) >= gitRefreshInterval) {
        card.gitCheckedAt = now;
        unawaited(refreshGitOf(card));
      }
    }
  }

  /// Shows loading only the first time; later reads replace the counts quietly.
  Future<void> refreshGitOf(OpenProjectStore card) async {
    if (card.state is! OpenProjectGitSuccessState) {
      card.state = OpenProjectGitState.loading();
    }

    final project = card.project;
    final paths = project.isGroup ? project.memberPaths : [project.path];
    final result = await gitRepository.getUnpushedCommits([
      for (final path in paths) GitRepositoryEntity(name: path, path: path),
    ]);

    await refreshSecretCountOf(card, paths);

    if (result.isFailure) {
      card.state = OpenProjectGitState.failure(result.failure);
      result.failure.throwError();
    }

    card.state = OpenProjectGitState.success(
      result.success.map(GitCountsEntity.of).fold(GitCountsEntity.zero, (
        sum,
        counts,
      ) {
        return sum + counts;
      }),
    );
  }

  Future<void> refreshSecretCountOf(
    OpenProjectStore card,
    List<String> paths,
  ) async {
    var count = 0;

    for (final path in paths) {
      final result = await secretsRepository.getSecretPaths(path);

      if (result.isFailure) {
        result.failure.throwError();
      }

      count += result.success.length;
    }

    card.secretCount = count;
  }

  Future<void> loadConversations(OpenProjectStore card) async {
    card.conversations = null;

    final result = await activityRepository.getConversations(
      card.project.name,
      card.project.path,
    );

    if (result.isFailure) {
      card.conversations = const [];
      result.failure.throwError();
    }

    card.conversations = result.success;
  }

  /// Shows the conversation where it is already open in the app, otherwise
  /// opens it again in a chat.
  Future<void> resume(
    ProjectIdentityEntity project,
    ProjectSessionEntity conversation,
  ) async {
    final openChat = terminalController.store.tabs
        .where((chat) => chat.sessionId == conversation.sessionId)
        .firstOrNull;

    if (openChat != null) {
      terminalController.showSession(openChat.id);
      return;
    }

    await terminalController.openChat(
      title: '${project.name} · ${conversation.title}',
      workingDirectory: project.path,
      addDirectories: project.memberPaths,
      resumeSessionId: conversation.sessionId,
      project: project,
    );
  }

  void closeProject(ProjectIdentityEntity project) {
    if (project.isGroup) {
      settings.set(ProjectTrackerSettings.openGroups, [
        for (final id in settings.get(ProjectTrackerSettings.openGroups))
          if (project.path.endsWith('/groups/$id') == false) id,
      ]);

      return;
    }

    settings.set(ProjectTrackerSettings.openProjects, [
      for (final name in settings.get(ProjectTrackerSettings.openProjects))
        if (name != project.name) name,
    ]);
  }

  Future<void> openChat(
    ProjectIdentityEntity project, {
    required String title,
  }) {
    return terminalController.openChat(
      title: '${project.name} · $title',
      workingDirectory: project.path,
      addDirectories: project.memberPaths,
      project: project,
    );
  }

  Future<void> loadRunOptions(OpenProjectStore card) async {
    final optionsResult = await runRepository.getRunOptions(card.project.name);

    if (optionsResult.isFailure) {
      card.runOptions = const [];
      optionsResult.failure.throwError();
    }

    card.runOptions = optionsResult.success;
    await _loadRunDeviceOf(card);
  }

  Future<void> _loadRunDeviceOf(OpenProjectStore card) async {
    final result = await runRepository.getRunDeviceOf(card.project.name);

    if (result.isFailure) {
      result.failure.throwError();
    }

    card.runDevice = result.success;
  }

  Future<void> loadDevicesOf(OpenProjectStore card) async {
    card.devices = null;
    final result = await runRepository.getDevices();

    if (result.isFailure) {
      card.devices = const [];
      result.failure.throwError();
    }

    card.devices = result.success;
  }

  /// Saved with the project, so it stays after the app closes.
  Future<void> setRunDeviceOf(OpenProjectStore card, String device) async {
    final result = await runRepository.setProjectDevice(
      card.project.name,
      device,
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    card.runDevice = device;
  }

  /// The run options dialog's own controller, for [card].
  RunOptionsEditorController runOptionsEditorOf(OpenProjectStore card) {
    return RunOptionsEditorController(runRepository, card: card);
  }

  /// A group runs each of its options not running yet; an option already
  /// running is shown instead of started twice.
  Future<void> runOption(OpenProjectStore card, RunOptionEntity option) async {
    if (option.isGroup) {
      for (final member in membersOf(card, option)) {
        if (runningSessionIdsOf(card, member).isEmpty) {
          await _start(card, member);
        }
      }

      return;
    }

    if (runningSessionIdsOf(card, option).firstOrNull case final sessionId?) {
      terminalController.showSession(sessionId);

      return;
    }

    await _start(card, option);
  }

  Future<void> stopOption(OpenProjectStore card, RunOptionEntity option) async {
    for (final sessionId in runningSessionIdsOf(card, option)) {
      await terminalController.closeSession(sessionId);
    }
  }

  Future<void> rerunOption(
    OpenProjectStore card,
    RunOptionEntity option,
  ) async {
    await stopOption(card, option);
    await runOption(card, option);
  }

  /// The run sessions open for [option], or for each of a group's options.
  List<String> runningSessionIdsOf(
    OpenProjectStore card,
    RunOptionEntity option,
  ) {
    final titles = {
      for (final runOption
          in option.isGroup ? membersOf(card, option) : [option])
        _runTitleOf(card, runOption),
    };
    final dock = terminalController.store;

    return [
      for (final session in dock.sessionsIn(DockSectionEnum.runs))
        if (titles.contains(session.title) &&
            dock.exitCodeOf(session.id) == null)
          session.id,
    ];
  }

  List<RunOptionEntity> membersOf(
    OpenProjectStore card,
    RunOptionEntity group,
  ) => [
    for (final option in card.runOptions ?? const <RunOptionEntity>[])
      if (option.isGroup == false && group.members.contains(option.name))
        option,
  ];

  String _runTitleOf(OpenProjectStore card, RunOptionEntity option) =>
      '${card.project.name} · ${option.name}';

  Future<void> _start(OpenProjectStore card, RunOptionEntity option) async {
    final targetResult = await runRepository.runTargetOf(
      card.project.name,
      option,
    );

    if (targetResult.isFailure) {
      targetResult.failure.throwError();
    }

    await terminalController.openSession(
      title: _runTitleOf(card, option),
      workingDirectory: targetResult.success.path,
      initialCommand: targetResult.success.command,
      isFlutterRun: true,
    );
  }

  Future<void> openIn(OpenProjectStore card, OpenInTargetEnum target) async {
    final folder = card.project.path;
    final result = await switch (target) {
      OpenInTargetEnum.files => desktopRepository.openInFiles(folder),
      OpenInTargetEnum.androidStudio => desktopRepository.openInAndroidStudio(
        folder,
      ),
      OpenInTargetEnum.terminal => desktopRepository.openInTerminal(folder),
    };

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  /// Opens the secrets of [card]; a group lists its members.
  Future<void> openSecrets(OpenProjectStore card) async {
    final projects = [
      for (final repository in gitController.repositoriesOf(card))
        ProjectIdentityEntity(name: repository.name, path: repository.path),
    ];

    await secretsController.open(projects, isBulk: card.project.isGroup);
  }

  /// Installs the project of [card] in a session titled [title].
  Future<void> install(OpenProjectStore card, {required String title}) async {
    final result = await installRepository.getInstallCommand(card.project.path);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await terminalController.openSession(
      title: title,
      workingDirectory: result.success.workingDirectory,
      initialCommand: result.success.initialCommand,
      isFlutterRun: true,
    );
  }
}
