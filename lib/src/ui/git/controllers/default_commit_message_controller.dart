import 'package:feature_git_components/feature_git_components.dart';

/// The [message] an empty commit message becomes before a commit.
class DefaultCommitMessageController {
  const DefaultCommitMessageController({this.message = 'bulk commit'});

  final String message;

  void fillQuickCommit(QuickCommitStore store) {
    final controller = store.messageController;

    if (controller.text.trim().isEmpty) {
      controller.text = message;
    }
  }

  void fillCommitReview(CommitReviewStore store) {
    for (final repository in store.repositories) {
      final controller = store.messageControllerOf(repository);

      if (controller.text.trim().isEmpty) {
        controller.text = message;
      }
    }
  }
}
