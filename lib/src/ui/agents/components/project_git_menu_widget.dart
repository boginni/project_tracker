import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';
import '../controllers/project_git_action_enum.dart';

/// The git button of [card]: fetch, commit and push the project.
class ProjectGitMenuWidget extends StatelessWidget {
  const ProjectGitMenuWidget({
    super.key,
    required this.card,
    required this.onAction,
    required this.onOpenRemotes,
  });

  final OpenProjectStore card;
  final ValueSetter<ProjectGitActionEnum> onAction;

  /// The Git remotes action, null for a group of [card]'s kind.
  final VoidCallback? onOpenRemotes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onOpenRemotes = this.onOpenRemotes;

    return MenuAnchor(
      controller: card.gitMenuController,
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.cloud_download_outlined),
          onPressed: () => onAction(ProjectGitActionEnum.fetch),
          child: Text(l10n.fetch),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.rule),
          onPressed: () => onAction(ProjectGitActionEnum.reviewAndCommit),
          child: Text(l10n.review_and_commit),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.commit),
          onPressed: () => onAction(ProjectGitActionEnum.commitAll),
          child: Text(l10n.commit_all_changes),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.auto_awesome),
          onPressed: () => onAction(ProjectGitActionEnum.agentCommits),
          child: Text(l10n.the_agent_commits),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.cloud_upload_outlined),
          onPressed: () => onAction(ProjectGitActionEnum.push),
          child: Text(l10n.push),
        ),
        if (onOpenRemotes != null)
          MenuItemButton(
            leadingIcon: const Icon(Icons.cloud_outlined),
            onPressed: onOpenRemotes,
            child: Text(l10n.git_remotes),
          ),
      ],
      builder: (context, menu, child) {
        return IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: l10n.git,
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.account_tree_outlined),
        );
      },
    );
  }
}
