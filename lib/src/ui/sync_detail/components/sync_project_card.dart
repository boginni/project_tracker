import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:markdown_diff/markdown_diff.dart';

import '../../../domain/dto/entities/sync_project_entity.dart';
import '../../../domain/dto/enums/deviation_severity_enum.dart';
import '../../../domain/dto/enums/fix_status_enum.dart';
import 'sync_claude_md_section.dart';
import 'sync_coverage_section.dart';
import 'sync_verdict_chip.dart';

class SyncProjectCard extends StatelessWidget {
  const SyncProjectCard({
    super.key,
    required this.entry,
    required this.isExpanded,
    required this.isSelectedForRefactor,
    required this.onToggleExpanded,
    required this.onToggleRefactor,
    required this.onOpenProject,
    required this.claudeMdDiffController,
    required this.onApplyClaudeMd,
    required this.onDiscardClaudeMd,
  });

  final SyncProjectEntity entry;
  final bool isExpanded;
  final bool isSelectedForRefactor;
  final VoidCallback onToggleExpanded;
  final VoidCallback onToggleRefactor;
  final VoidCallback onOpenProject;
  final MarkdownDiffController? claudeMdDiffController;
  final VoidCallback onApplyClaudeMd;
  final VoidCallback onDiscardClaudeMd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final report = entry.report;
    final refactor = report?.refactor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            onTap: onToggleExpanded,
            leading: report?.needsRefactor ?? false
                ? Checkbox(
                    value: isSelectedForRefactor,
                    onChanged: (_) => onToggleRefactor(),
                  )
                : const SizedBox(width: 40, child: Icon(Icons.folder_outlined)),
            title: Text(entry.project.name),
            subtitle: report == null || report.summary.isEmpty
                ? null
                : Text(
                    report.summary,
                    maxLines: isExpanded ? null : 2,
                    overflow: isExpanded ? null : TextOverflow.ellipsis,
                  ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (entry.claudeMdSuggestion?.isPending ?? false)
                  Tooltip(
                    message: context.l10n.claude_md_suggestion_ready,
                    child: const Icon(Icons.description_outlined),
                  ),
                SyncVerdictChip(report: report),
                Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
          if (isExpanded && report != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (report.deviations.isNotEmpty) ...[
                    Text(
                      context.l10n.deviations,
                      style: theme.textTheme.titleSmall,
                    ),
                    for (final deviation in report.deviations)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          StatusChipWidget(
                            label: switch (deviation.severity) {
                              DeviationSeverityEnum.fine => context.l10n.fine,
                              DeviationSeverityEnum.minor => context.l10n.minor,
                              DeviationSeverityEnum.major => context.l10n.major,
                            },
                            tone: switch (deviation.severity) {
                              DeviationSeverityEnum.fine =>
                                StatusToneEnum.positive,
                              DeviationSeverityEnum.minor =>
                                StatusToneEnum.warning,
                              DeviationSeverityEnum.major =>
                                StatusToneEnum.negative,
                            },
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      deviation.title,
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                    if (deviation.isFixed)
                                      StatusChipWidget(
                                        label: context.l10n.fixed,
                                        tone: StatusToneEnum.positive,
                                        icon: Icons.check,
                                      ),
                                  ],
                                ),
                                if (deviation.rule.isNotEmpty)
                                  SelectableText(
                                    deviation.rule,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                if (deviation.description.isNotEmpty)
                                  SelectableText(deviation.description),
                                for (final example in deviation.examples)
                                  SelectableText(
                                    example,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                  if (report.coverage.isNotEmpty)
                    SyncCoverageSection(coverage: report.coverage),
                  if ((
                        entry.claudeMdSuggestion,
                        claudeMdDiffController,
                      )
                      case (final suggestion?, final diffController?))
                    SyncClaudeMdSection(
                      suggestion: suggestion,
                      diffController: diffController,
                      onApply: onApplyClaudeMd,
                      onDiscard: onDiscardClaudeMd,
                    ),
                  if (refactor != null) ...[
                    Row(
                      spacing: 8,
                      children: [
                        Text(
                          context.l10n.suggested_refactor,
                          style: theme.textTheme.titleSmall,
                        ),
                        if (report.refactorStatus case final status?)
                          StatusChipWidget(
                            label: switch (status) {
                              FixStatusEnum.requested => context.l10n.running,
                              FixStatusEnum.done => context.l10n.done,
                              FixStatusEnum.failed => context.l10n.failed,
                            },
                            tone: switch (status) {
                              FixStatusEnum.requested => StatusToneEnum.neutral,
                              FixStatusEnum.done => StatusToneEnum.positive,
                              FixStatusEnum.failed => StatusToneEnum.negative,
                            },
                          ),
                      ],
                    ),
                    SelectableText(
                      context.l10n.x_files_y(
                        refactor.affectedFiles,
                        refactor.summary,
                      ),
                    ),
                    if (refactor.suggestion.isNotEmpty)
                      SelectableText(refactor.suggestion),
                    if (report.refactorSummary.isNotEmpty)
                      SelectableText(
                        report.refactorSummary,
                        style: const TextStyle(fontStyle: FontStyle.italic),
                      ),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onOpenProject,
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text(context.l10n.open_project),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
