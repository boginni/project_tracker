import 'package:app_l10n/app_l10n.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';

class ProjectsGitMenuWidget extends StatelessWidget {
  const ProjectsGitMenuWidget({
    super.key,
    required this.isBusy,
    required this.texts,
    required this.onFetch,
    required this.onClone,
    required this.onReviewCommits,
    required this.onCommitWithOneMessage,
    required this.onCommitWithClaude,
    required this.onPush,
    required this.onCommitAndPush,
  });

  final bool isBusy;
  final GitTextsEntity texts;
  final VoidCallback onFetch;
  final VoidCallback onClone;
  final VoidCallback onReviewCommits;
  final VoidCallback onCommitWithOneMessage;
  final VoidCallback onCommitWithClaude;
  final VoidCallback onPush;
  final VoidCallback onCommitAndPush;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.cloud_download_outlined),
          onPressed: onFetch,
          child: Text(texts.fetch),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.download_for_offline_outlined),
          onPressed: onClone,
          child: Text(l10n.clone_the_missing_ones),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.rate_review_outlined),
          onPressed: onReviewCommits,
          child: Text(texts.reviewAndCommit),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.short_text),
          onPressed: onCommitWithOneMessage,
          child: Text(texts.oneMessageForAll),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.auto_awesome),
          onPressed: onCommitWithClaude,
          child: Text(l10n.the_agent_commits_each),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.cloud_upload_outlined),
          onPressed: onPush,
          child: Text(texts.push),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.publish_outlined),
          onPressed: onCommitAndPush,
          child: Text(l10n.commit_and_push),
        ),
      ],
      builder: (context, menu, child) {
        return IconButton(
          tooltip: l10n.git,
          onPressed: isBusy
              ? null
              : () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.commit),
        );
      },
    );
  }
}
