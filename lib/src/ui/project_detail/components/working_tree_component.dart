import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../../domain/dto/entities/working_tree_entity.dart';
import '../../../domain/dto/enums/file_change_kind_enum.dart';
import 'change_tree_builder.dart';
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
                ..._folderTiles(
                  context,
                  const ChangeTreeBuilder().build([...diffs, ...untracked]),
                  depth: 0,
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

  static const _indentPerLevel = 20.0;

  List<Widget> _folderTiles(
    BuildContext context,
    ChangeFolderNode folder, {
    required int depth,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return [
      for (final child in folder.folders) ...[
        ListTile(
          dense: true,
          contentPadding: EdgeInsetsDirectional.only(
            start: 16 + depth * _indentPerLevel,
            end: 16,
          ),
          onTap: () => onToggleFolder(child.path),
          leading: Icon(
            collapsedFolders.contains(child.path)
                ? Icons.folder_outlined
                : Icons.folder_open_outlined,
          ),
          title: Text(
            child.name,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                context.l10n.x_files(child.fileCount),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              Text(
                '+${child.addedLines}',
                style: TextStyle(color: colorScheme.primary),
              ),
              Text(
                '-${child.removedLines}',
                style: TextStyle(color: colorScheme.error),
              ),
              Icon(
                collapsedFolders.contains(child.path)
                    ? Icons.chevron_right
                    : Icons.expand_more,
              ),
            ],
          ),
        ),
        if (!collapsedFolders.contains(child.path))
          ..._folderTiles(context, child, depth: depth + 1),
      ],
      for (final file in folder.files)
        FileChangeTile(
          diff: file,
          label: file.path.split('/').last,
          indent: depth * _indentPerLevel,
          isExpanded: expandedPaths.contains(file.path),
          onToggle: () => onToggle(file.path),
        ),
    ];
  }
}
