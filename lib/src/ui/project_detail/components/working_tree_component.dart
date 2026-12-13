import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../../domain/dto/entities/working_tree_entity.dart';
import '../../../domain/dto/enums/file_change_kind_enum.dart';
import '../entities/change_folder_entity.dart';
import 'change_folder_widget.dart';
import 'file_change_tile.dart';

class WorkingTreeComponent extends StatelessWidget {
  const WorkingTreeComponent({
    super.key,
    required this.workingTree,
    required this.diffs,
    required this.expandedPaths,
    required this.collapsedFolders,
    required this.showsFolders,
    required this.onToggle,
    required this.onToggleFolder,
    required this.onToggleShowsFolders,
  });

  final WorkingTreeEntity? workingTree;
  final List<HarnessFileDiffEntity> diffs;
  final Set<String> expandedPaths;
  final Set<String> collapsedFolders;
  final bool showsFolders;
  final ValueSetter<String> onToggle;
  final ValueSetter<String> onToggleFolder;
  final VoidCallback onToggleShowsFolders;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final workingTree = this.workingTree;
    final diffPaths = {for (final diff in diffs) diff.path};
    final untracked = [
      for (final file in workingTree?.files ?? const [])
        if (!diffPaths.contains(file.path))
          HarnessFileDiffEntity(
            path: file.path,
            kind: FileChangeKindEnum.added,
            lines: const [],
          ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.uncommitted_work,
                    style: textTheme.titleMedium,
                  ),
                ),
                if (workingTree != null && workingTree.files.isNotEmpty)
                  IconButton(
                    tooltip: showsFolders
                        ? context.l10n.show_as_list
                        : context.l10n.show_as_folders,
                    onPressed: onToggleShowsFolders,
                    icon: Icon(
                      showsFolders ? Icons.list : Icons.account_tree_outlined,
                    ),
                  ),
              ],
            ),
            if (workingTree == null)
              Text(context.l10n.not_a_git_repository)
            else ...[
              Text(
                [
                  workingTree.branch,
                  if (workingTree.ahead > 0)
                    context.l10n.x_commits_to_push(workingTree.ahead),
                  if (workingTree.behind > 0)
                    context.l10n.x_commits_behind(workingTree.behind),
                ].join(' · '),
                style: textTheme.labelLarge,
              ),
              if (workingTree.files.isEmpty)
                Text(context.l10n.nothing_to_commit)
              else if (showsFolders)
                ChangeFolderWidget(
                  folder: changeFolderOf([...diffs, ...untracked]),
                  depth: 0,
                  expandedPaths: expandedPaths,
                  collapsedFolders: collapsedFolders,
                  onToggle: onToggle,
                  onToggleFolder: onToggleFolder,
                )
              else
                for (final diff in [...diffs, ...untracked])
                  FileChangeTile(
                    diff: diff,
                    isExpanded: expandedPaths.contains(diff.path),
                    onToggle: () => onToggle(diff.path),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}
