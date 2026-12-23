import 'package:app_l10n/app_l10n.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';

import 'projects_git_menu_widget.dart';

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
    required this.onClone,
    required this.onReviewCommits,
    required this.onCommitWithOneMessage,
    required this.onCommitWithClaude,
    required this.onPush,
    required this.onCommitAndPush,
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
  final VoidCallback onClone;
  final VoidCallback onReviewCommits;
  final VoidCallback onCommitWithOneMessage;
  final VoidCallback onCommitWithClaude;
  final VoidCallback onPush;
  final VoidCallback onCommitAndPush;
  final VoidCallback onSecrets;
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
            ProjectsGitMenuWidget(
              isBusy: isBusy,
              texts: texts,
              onFetch: onFetch,
              onClone: onClone,
              onReviewCommits: onReviewCommits,
              onCommitWithOneMessage: onCommitWithOneMessage,
              onCommitWithClaude: onCommitWithClaude,
              onPush: onPush,
              onCommitAndPush: onCommitAndPush,
            ),
            IconButton(
              tooltip: l10n.secrets,
              onPressed: isBusy ? null : onSecrets,
              icon: const Icon(Icons.key_outlined),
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
