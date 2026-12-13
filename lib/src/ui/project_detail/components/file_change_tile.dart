import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../../domain/dto/enums/diff_line_kind_enum.dart';
import '../../../domain/dto/enums/file_change_kind_enum.dart';

class FileChangeTile extends StatelessWidget {
  const FileChangeTile({
    super.key,
    required this.diff,
    required this.isExpanded,
    required this.onToggle,
    this.label,
    this.indent = 0,
  });

  final HarnessFileDiffEntity diff;
  final bool isExpanded;
  final VoidCallback onToggle;
  final String? label;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          dense: true,
          contentPadding: EdgeInsetsDirectional.only(
            start: 16 + indent,
            end: 16,
          ),
          onTap: onToggle,
          leading: Icon(
            switch (diff.kind) {
              FileChangeKindEnum.added => Icons.add_circle_outline,
              FileChangeKindEnum.modified => Icons.edit_outlined,
              FileChangeKindEnum.deleted => Icons.remove_circle_outline,
            },
          ),
          title: Text(
            label ?? diff.path,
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
                  CodeDiffLineEntity(
                    type: switch (line.kind) {
                      DiffLineKindEnum.hunk => CodeDiffLineTypeEnum.hunk,
                      DiffLineKindEnum.context => CodeDiffLineTypeEnum.context,
                      DiffLineKindEnum.added => CodeDiffLineTypeEnum.added,
                      DiffLineKindEnum.removed => CodeDiffLineTypeEnum.removed,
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
