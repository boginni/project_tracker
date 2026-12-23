import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';

import 'app_git_texts.dart';
import 'controllers/default_commit_message_controller.dart';

/// The git dialogs with an empty message as [DefaultCommitMessageController].
extension AppGitDialogsExtension on BuildContext {
  Future<void> showAppCommitReview(CommitReviewController controller) {
    const defaultMessage = DefaultCommitMessageController();

    return showDialog<void>(
      context: this,
      builder: (context) {
        return CommitReviewDialog(
          store: controller.store,
          texts: getAppGitTexts(context),
          onToggleFile: controller.toggleFile,
          onCommit: () async {
            defaultMessage.fillCommitReview(controller.store);
            await controller.commit();
          },
          onRetry: controller.load,
        );
      },
    );
  }

  Future<void> showAppQuickCommit(QuickCommitController controller) {
    const defaultMessage = DefaultCommitMessageController();

    return showDialog<void>(
      context: this,
      builder: (context) {
        return QuickCommitDialog(
          store: controller.store,
          texts: getAppGitTexts(context),
          onCommit: () async {
            defaultMessage.fillQuickCommit(controller.store);
            await controller.commit();
          },
        );
      },
    );
  }

  Future<void> showAppPushReview(PushReviewController controller) {
    return showDialog<void>(
      context: this,
      builder: (context) {
        return PushReviewDialog(
          store: controller.store,
          texts: getAppGitTexts(context),
          onToggleRepository: controller.toggleRepository,
          onPush: controller.push,
          onRetry: controller.load,
        );
      },
    );
  }
}
