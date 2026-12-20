import 'dart:async';

import 'package:feature_git/feature_git.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../../../domain/repositories/agent_repository.dart';
import '../../../domain/repositories/project_activity_repository.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'agents_store.dart';
import 'open_project_store.dart';

class AgentsController {
  final AgentRepository repository;
  final ProjectRepository projectRepository;
  final ProjectActivityRepository activityRepository;
  final GitOperationsRepository gitRepository;
  final Settings settings;
  final AgentsStore store;
  final TerminalController terminalController;

  /// How old a card's git counts may get before the next poll reads them again.
  final Duration gitRefreshInterval;

  const AgentsController(
    this.repository,
    this.projectRepository,
    this.activityRepository,
    this.gitRepository,
    this.settings, {
    required this.store,
    required this.terminalController,
    this.gitRefreshInterval = const Duration(seconds: 30),
  });

  void init() {
    store.openProjectsSubscription ??= settings
        .watch(ProjectTrackerSettings.openProjects)
        .listen(loadOpenProjects);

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

  /// Each card on its own, at the same time.
  void refreshGit() {
    final now = DateTime.now();

    for (final card in store.openProjects) {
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

    final result = await gitRepository.getUnpushedCommits([
      GitRepositoryEntity(name: card.project.name, path: card.project.path),
    ]);

    if (result.isFailure) {
      card.state = OpenProjectGitState.failure(result.failure);
      result.failure.throwError();
    }

    card.state = OpenProjectGitState.success(result.success.single);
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
      resumeSessionId: conversation.sessionId,
      project: project,
    );
  }

  void closeProject(ProjectIdentityEntity project) {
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
      project: project,
    );
  }
}
