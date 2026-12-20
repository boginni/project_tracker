import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/workspace_agent_entity.dart';
import '../../../domain/dto/params/story_params_entity.dart';
import '../../../domain/dto/params/task_params_entity.dart';
import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/desktop_repository.dart';
import '../../../domain/repositories/tracker_watch_repository.dart';
import '../../../domain/repositories/workspace_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'story_detail_store.dart';

class StoryDetailController {
  final WorkspaceRepository repository;
  final DesktopRepository desktopRepository;
  final TrackerWatchRepository watchRepository;
  final String? workspaceId;
  final String? id;
  final StoryDetailStore store;
  final TerminalController terminalController;

  const StoryDetailController(
    this.repository,
    this.desktopRepository,
    this.watchRepository, {
    required this.workspaceId,
    required this.id,
    required this.store,
    required this.terminalController,
  });

  Future<void> init() async {
    if (store.state is StoryDetailStoreInitialState) {
      store.state = StoryDetailStoreState.loading();
      await refresh();
    }
  }

  void startWatchingChanges() {
    store.changesSubscription ??= watchRepository.watchChanges().listen(
      onChanges,
    );
  }

  void stopWatchingChanges() {
    unawaited(store.changesSubscription?.cancel());
    store.changesSubscription = null;
  }

  void onChanges(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }

    unawaited(refresh());
  }

  Future<void> retry() async {
    store.state = StoryDetailStoreState.loading();
    await refresh();
  }

  StoryParamsEntity? _params({String message = ''}) {
    final workspaceId = this.workspaceId;
    final id = this.id;

    if (workspaceId == null ||
        workspaceId.isEmpty ||
        id == null ||
        id.isEmpty) {
      return null;
    }

    return StoryParamsEntity(
      workspaceId: workspaceId,
      storyId: id,
      message: message,
    );
  }

  Future<void> refresh() async {
    final params = _params();

    if (params == null) {
      final failure = StoryNotFoundFailure(id ?? '', StackTrace.current);

      store.state = StoryDetailStoreState.failure(failure);
      failure.throwError();
    }

    final result = await repository.getStory(params);

    if (result.isFailure) {
      store.state = StoryDetailStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = StoryDetailStoreState.success(result.success);
  }

  Future<void> sendToProductOwner() => _startAgent(repository.startRefinement);

  Future<void> approveStory() => _startAgent(repository.approveStory);

  Future<void> requestStoryChanges() =>
      _startAgent(repository.requestStoryChanges, needsMessage: true);

  Future<void> requestPlanChanges() =>
      _startAgent(repository.requestPlanChanges, needsMessage: true);

  Future<void> resumeAgent() => _startAgent(repository.resumeStoryAgent);

  Future<void> approvePlan() => _run(repository.approvePlan);

  Future<void> completeStory() => _run(repository.completeStory);

  void startAnswering(String taskId) {
    store.answerController.clear();
    store.answeringTaskId = taskId;
  }

  void cancelAnswering() {
    store.answeringTaskId = null;
  }

  Future<void> answerTask() async {
    final params = _params();
    final taskId = store.answeringTaskId;

    if (params == null || taskId == null || store.isWorking) {
      return;
    }

    store.isWorking = true;

    final result = await repository.answerTask(
      TaskParamsEntity(
        workspaceId: params.workspaceId,
        storyId: params.storyId,
        taskId: taskId,
        message: store.answerController.text,
      ),
    );

    if (result.isFailure) {
      store.isWorking = false;
      result.failure.throwError();
    }

    store.answeringTaskId = null;
    await _launch(result.success);
    store.isWorking = false;
    await refresh();
  }

  void toggleBrief() {
    store.isBriefExpanded = !store.isBriefExpanded;
  }

  Future<void> openFile(String path) async {
    final result = await desktopRepository.openFile(path);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> _startAgent(
    Future<Result<WorkspaceAgentEntity>> Function(StoryParamsEntity params)
    step, {
    bool needsMessage = false,
  }) async {
    final message = store.messageController.text.trim();

    if (needsMessage && message.isEmpty) {
      return;
    }

    await _run((params) async {
      final result = await step(params);

      if (result.isSuccess) {
        store.messageController.clear();
        await _launch(result.success);
      }

      return result;
    }, message: message);
  }

  Future<void> _run(
    Future<Result<Object?>> Function(StoryParamsEntity params) step, {
    String message = '',
  }) async {
    final params = _params(message: message);

    if (params == null || store.isWorking) {
      return;
    }

    store.isWorking = true;

    final result = await step(params);

    store.isWorking = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    await refresh();
  }

  Future<void> _launch(WorkspaceAgentEntity agent) {
    final brief = agent.brief;

    return terminalController.openClaude(
      title: agent.name,
      workingDirectory: brief.workingDirectory,
      addDirectories: brief.addDirectories,
      prompt: brief.prompt,
      sessionId: brief.sessionId,
      resumeSessionId: agent.resumeSessionId,
    );
  }
}
