import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../../domain/dto/enums/diff_line_kind_enum.dart';
import '../../../domain/dto/enums/file_change_kind_enum.dart';

class FileDiffTile extends StatelessWidget {
  const FileDiffTile({
    super.key,
    required this.diff,
    required this.isExpanded,
    required this.onToggle,
  });

  final HarnessFileDiffEntity diff;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          dense: true,
          onTap: onToggle,
          leading: Icon(
            switch (diff.kind) {
              FileChangeKind.added => Icons.add_circle_outline,
              FileChangeKind.modified => Icons.edit_outlined,
              FileChangeKind.deleted => Icons.remove_circle_outline,
            },
          ),
          title: Text(
            diff.path,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                '+${diff.addedLines}',
                style: TextStyle(color: colorScheme.primary),
              ),
              Text(
                '-${diff.removedLines}',
                style: TextStyle(color: colorScheme.error),
              ),
              Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
            ],
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: CodeDiffWidget(
              lines: [
                for (final line in diff.lines)
                  CodeDiffLine(
                    type: switch (line.kind) {
                      DiffLineKind.hunk => CodeDiffLineType.hunk,
                      DiffLineKind.context => CodeDiffLineType.context,
                      DiffLineKind.added => CodeDiffLineType.added,
                      DiffLineKind.removed => CodeDiffLineType.removed,
                    },
                    text: line.text,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
