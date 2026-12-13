import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../../domain/dto/entities/project_changes_entity.dart';
import '../../../domain/dto/enums/file_change_kind_enum.dart';
import 'change_diff_tile.dart';

class CommitReviewCard extends StatelessWidget {
  const CommitReviewCard({
    super.key,
    required this.changes,
    required this.messageController,
    required this.isEnabled,
    required this.expandedPaths,
    required this.onTogglePath,
  });

  final ProjectChangesEntity changes;
  final TextEditingController messageController;
  final bool isEnabled;
  final Set<String> expandedPaths;
  final ValueSetter<String> onTogglePath;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              [
                changes.project.name,
                ?changes.workingTree?.branch,
              ].join(' · '),
              style: Theme.of(
                context,
              ).textTheme.titleMedium,
            ),
            if (!changes.hasChanges)
              Text(context.l10n.nothing_to_commit)
            else ...[
              TextField(
                controller: messageController,
                enabled: isEnabled,
                decoration: InputDecoration(
                  labelText: context.l10n.commit_message,
                  helperText: context.l10n.leave_empty_to_skip_this_project,
                ),
              ),
              for (final diff in [
                ...changes.diffs,
                for (final path in changes.untrackedPaths)
                  HarnessFileDiffEntity(
                    path: path,
                    kind: FileChangeKindEnum.added,
                    lines: const [],
                  ),
              ])
                ChangeDiffTile(
                  diff: diff,
                  isExpanded: expandedPaths.contains(
                    '${changes.project.name}/${diff.path}',
                  ),
                  onToggle: () => onTogglePath(
                    '${changes.project.name}/${diff.path}',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
