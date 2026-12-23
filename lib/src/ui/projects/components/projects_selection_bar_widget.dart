import 'package:app_l10n/app_l10n.dart';
import '../../secrets/controllers/secrets_direction_enum.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';

/// What to do with the selected projects; git sits behind one menu so the bar
/// fits the list's width.
class ProjectsSelectionBarWidget extends StatelessWidget {
  const ProjectsSelectionBarWidget({
    super.key,
    required this.count,
    required this.isBusy,
    required this.texts,
    required this.onClear,
    required this.onFetch,
    required this.onReviewCommits,
    required this.onCommitWithOneMessage,
    required this.onCommitWithClaude,
    required this.onPush,
    required this.onSecrets,
    required this.onOpenInAgents,
    required this.onRun,
    required this.onBroadcast,
  });

  final int count;
  final bool isBusy;
  final GitTextsEntity texts;
  final VoidCallback onClear;
  final VoidCallback onFetch;
  final VoidCallback onReviewCommits;
  final VoidCallback onCommitWithOneMessage;
  final VoidCallback onCommitWithClaude;
  final VoidCallback onPush;
  final ValueSetter<SecretsDirectionEnum> onSecrets;
  final VoidCallback onOpenInAgents;
  final VoidCallback onRun;
  final VoidCallback onBroadcast;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: texts.clearSelection,
              onPressed: onClear,
              icon: const Icon(Icons.close),
            ),
            Expanded(
              child: Text(
                texts.xSelected(count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isBusy)
              const Padding(
                padding: EdgeInsets.all(8),
                child: SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            MenuAnchor(
              menuChildren: [
                MenuItemButton(
                  leadingIcon: const Icon(Icons.cloud_download_outlined),
                  onPressed: onFetch,
                  child: Text(texts.fetch),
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
                const Divider(),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.lock_outline),
                  onPressed: () => onSecrets(SecretsDirectionEnum.push),
                  child: Text(l10n.push_secrets),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.lock_open_outlined),
                  onPressed: () => onSecrets(SecretsDirectionEnum.pull),
                  child: Text(l10n.pull_secrets),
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
            ),
            IconButton(
              tooltip: l10n.broadcast,
              onPressed: onBroadcast,
              icon: const Icon(Icons.campaign_outlined),
            ),
            IconButton(
              tooltip: l10n.open_in_agents,
              onPressed: onOpenInAgents,
              icon: const Icon(Icons.push_pin_outlined),
            ),
            IconButton(
              tooltip: l10n.run,
              onPressed: onRun,
              icon: const Icon(Icons.play_arrow),
            ),
          ],
        ),
      ),
    );
  }
}
