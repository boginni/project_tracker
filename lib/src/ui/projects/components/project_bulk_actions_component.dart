import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/commit_mode_enum.dart';

class ProjectBulkActionsComponent extends StatelessWidget {
  const ProjectBulkActionsComponent({
    super.key,
    required this.count,
    required this.isBusy,
    required this.onFetch,
    required this.onCommit,
    required this.onRun,
    required this.onClear,
  });

  final int count;
  final bool isBusy;
  final VoidCallback onFetch;
  final ValueSetter<CommitModeEnum> onCommit;
  final VoidCallback onRun;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: context.l10n.clear_selection,
              onPressed: onClear,
              icon: const Icon(Icons.close),
            ),
            Expanded(child: Text(context.l10n.x_selected(count))),
            if (isBusy)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            IconButton(
              tooltip: context.l10n.fetch,
              onPressed: isBusy ? null : onFetch,
              icon: const Icon(Icons.cloud_download_outlined),
            ),
            PopupMenuButton<CommitModeEnum>(
              tooltip: context.l10n.commit,
              enabled: !isBusy,
              icon: const Icon(Icons.check_circle_outline),
              onSelected: onCommit,
              itemBuilder: (context) {
                return [
                  PopupMenuItem(
                    value: CommitModeEnum.review,
                    child: ListTile(
                      leading: const Icon(Icons.rate_review_outlined),
                      title: Text(context.l10n.review_and_commit),
                      subtitle: Text(
                        context.l10n.see_each_diff_and_write_messages,
                      ),
                    ),
                  ),
                  PopupMenuItem(
                    value: CommitModeEnum.oneMessage,
                    child: ListTile(
                      leading: const Icon(Icons.short_text),
                      title: Text(context.l10n.one_message_for_all),
                      subtitle: Text(
                        context.l10n.commits_everything_in_each_project,
                      ),
                    ),
                  ),
                  PopupMenuItem(
                    value: CommitModeEnum.claude,
                    child: ListTile(
                      leading: const Icon(Icons.auto_awesome),
                      title: Text(context.l10n.claude_commits_each),
                      subtitle: Text(
                        context.l10n.one_agent_per_project_writes_messages,
                      ),
                    ),
                  ),
                ];
              },
            ),
            IconButton(
              tooltip: context.l10n.run,
              onPressed: onRun,
              icon: const Icon(Icons.play_arrow),
            ),
          ],
        ),
      ),
    );
  }
}
