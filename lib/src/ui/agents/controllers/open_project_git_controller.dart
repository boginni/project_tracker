import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';

import '../../git/agent_commit_prompt.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'open_project_store.dart';

/// The git menu of an [OpenProjectStore], on every member of a group.
class OpenProjectGitController {
  const OpenProjectGitController(
    this.gitRepository, {
    required this.terminalController,
    required this.quickCommitController,
    required this.commitReviewController,
    required this.pushReviewController,
  });

  final GitOperationsRepository gitRepository;
  final TerminalController terminalController;
  final QuickCommitController quickCommitController;
  final CommitReviewController commitReviewController;
  final PushReviewController pushReviewController;

  List<GitRepositoryEntity> repositoriesOf(OpenProjectStore card) {
    final project = card.project;

    if (project.isGroup == false) {
      return [GitRepositoryEntity(name: project.name, path: project.path)];
    }

    return [
      for (final path in project.memberPaths)
        GitRepositoryEntity(name: path.split('/').last, path: path),
    ];
  }

  Future<List<GitActionResultEntity>> fetch(OpenProjectStore card) async {
    final result = await gitRepository.fetch(repositoriesOf(card));

    if (result.isFailure) {
      result.failure.throwError();
    }

    return result.success.where((action) => action.isSuccess == false).toList();
  }

  Future<void> startCommitReview(OpenProjectStore card) async {
    await commitReviewController.start(repositoriesOf(card));
  }

  void startQuickCommit(OpenProjectStore card) {
    quickCommitController.start(repositoriesOf(card));
  }

  Future<void> startPushReview(OpenProjectStore card) async {
    await pushReviewController.start(repositoriesOf(card));
  }

  /// Opens one agent per repository of [card], each titled after [title].
  Future<void> commitWithAgent(
    OpenProjectStore card, {
    required String title,
  }) async {
    for (final repository in repositoriesOf(card)) {
      await terminalController.openAgentTerminal(
        title: '${repository.name} · $title',
        workingDirectory: repository.path,
        prompt: agentCommitPrompt,
      );
    }
  }
}
