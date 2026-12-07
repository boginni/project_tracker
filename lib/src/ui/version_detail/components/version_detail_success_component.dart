import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/harness_version_detail_entity.dart';
import '../../../domain/dto/entities/tracked_project_entity.dart';
import '../../../domain/dto/enums/diff_line_kind_enum.dart';
import 'affected_projects_component.dart';

class VersionDetailSuccessComponent extends StatelessWidget {
  const VersionDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.onApplyToBehind,
    required this.onAskRefactor,
  });

  final HarnessVersionDetailEntity detail;
  final VoidCallback onApplyToBehind;
  final ValueSetter<TrackedProjectEntity> onAskRefactor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final version = detail.version;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(version.message, style: textTheme.headlineSmall),
        SelectableText(
          '${version.hash} · '
          '${DateFormat.yMMMd(locale).add_Hm().format(version.date)}',
          style: textTheme.labelMedium?.copyWith(fontFamily: 'monospace'),
        ),
        const SizedBox(height: 24),
        if (detail.affectedProjects.isNotEmpty) ...[
          AffectedProjectsComponent(
            projects: detail.affectedProjects,
            behindCount: detail.behindProjects.length,
            onApplyToBehind: onApplyToBehind,
            onAskRefactor: onAskRefactor,
          ),
          const SizedBox(height: 24),
        ],
        for (final diff in detail.diffs) ...[
          Text(
            diff.path,
            style: textTheme.titleSmall?.copyWith(fontFamily: 'monospace'),
          ),
          const SizedBox(height: 8),
          CodeDiffWidget(
            lines: [
              for (final line in diff.lines)
                CodeDiffLine(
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
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
