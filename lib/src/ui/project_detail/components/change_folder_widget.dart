import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../entities/change_folder_entity.dart';
import 'file_change_tile.dart';

class ChangeFolderWidget extends StatelessWidget {
  const ChangeFolderWidget({
    super.key,
    required this.folder,
    required this.depth,
    required this.expandedPaths,
    required this.collapsedFolders,
    required this.onToggle,
    required this.onToggleFolder,
  });

  final ChangeFolderEntity folder;
  final int depth;
  final Set<String> expandedPaths;
  final Set<String> collapsedFolders;
  final ValueSetter<String> onToggle;
  final ValueSetter<String> onToggleFolder;

  @override
  Widget build(BuildContext context) {
    const indentPerLevel = 20.0;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        for (final child in folder.folders) ...[
          ListTile(
            dense: true,
            contentPadding: EdgeInsetsDirectional.only(
              start: 16 + depth * indentPerLevel,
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
          if (collapsedFolders.contains(child.path) == false)
            ChangeFolderWidget(
              folder: child,
              depth: depth + 1,
              expandedPaths: expandedPaths,
              collapsedFolders: collapsedFolders,
              onToggle: onToggle,
              onToggleFolder: onToggleFolder,
            ),
        ],

        for (final file in folder.files)
          FileChangeTile(
            diff: file,
            label: file.path.split('/').last,
            indent: depth * indentPerLevel,
            isExpanded: expandedPaths.contains(file.path),
            onToggle: () => onToggle(file.path),
          ),
      ],
    );
  }
}
