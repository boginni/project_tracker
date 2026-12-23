import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ProjectGitMenuWidget extends StatelessWidget {
  const ProjectGitMenuWidget({
    super.key,
    required this.onFetch,
    required this.onReviewAndCommit,
    required this.onCommitAll,
    required this.onAgentCommits,
    required this.onPush,
    required this.onOpenRemotes,
  });

  final VoidCallback onFetch;
  final VoidCallback onReviewAndCommit;
  final VoidCallback onCommitAll;
  final VoidCallback onAgentCommits;
  final VoidCallback onPush;
  final VoidCallback onOpenRemotes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.cloud_download_outlined),
          onPressed: onFetch,
          child: Text(l10n.fetch),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.rule),
          onPressed: onReviewAndCommit,
          child: Text(l10n.review_and_commit),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.commit),
          onPressed: onCommitAll,
          child: Text(l10n.commit_all_changes),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.auto_awesome),
          onPressed: onAgentCommits,
          child: Text(l10n.the_agent_commits),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.cloud_upload_outlined),
          onPressed: onPush,
          child: Text(l10n.push),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.cloud_outlined),
          onPressed: onOpenRemotes,
          child: Text(l10n.git_remotes),
        ),
      ],
      builder: (context, menu, child) {
        return IconButton(
          tooltip: l10n.git,
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.account_tree_outlined),
        );
      },
    );
  }
}
