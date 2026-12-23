import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';

import '../../git/agent_commit_prompt.dart';
import '../../git_remotes/controllers/git_remotes_controller.dart';
import '../../terminal/controllers/terminal_controller.dart';

/// The project page's git menu on one [GitRepositoryEntity].
class ProjectGitController {
  const ProjectGitController(
    this.gitRepository, {
    required this.terminalController,
    required this.quickCommitController,
    required this.commitReviewController,
    required this.pushReviewController,
    required this.gitRemotesController,
  });

  final GitOperationsRepository gitRepository;
  final TerminalController terminalController;
  final QuickCommitController quickCommitController;
  final CommitReviewController commitReviewController;
  final PushReviewController pushReviewController;
  final GitRemotesController gitRemotesController;

  Future<String?> fetch(GitRepositoryEntity repository) async {
    final result = await gitRepository.fetch([repository]);

    if (result.isFailure) {
      result.failure.throwError();
    }

    for (final action in result.success) {
      if (action.isSuccess == false) {
        return action.output;
      }
    }

    return null;
  }

  Future<void> startCommitReview(GitRepositoryEntity repository) async {
    await commitReviewController.start([repository]);
  }

  void startQuickCommit(GitRepositoryEntity repository) {
    quickCommitController.start([repository]);
  }

  Future<void> startPushReview(GitRepositoryEntity repository) async {
    await pushReviewController.start([repository]);
  }

  Future<void> commitWithAgent(
    GitRepositoryEntity repository, {
    required String title,
  }) async {
    await terminalController.openAgentTerminal(
      title: '${repository.name} · $title',
      workingDirectory: repository.path,
      prompt: agentCommitPrompt,
    );
  }

  Future<void> openRemotes(GitRepositoryEntity repository) async {
    await gitRemotesController.open(
      name: repository.name,
      path: repository.path,
    );
  }
}
