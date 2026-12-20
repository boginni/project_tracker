import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:markdown_diff/markdown_diff.dart';
import '../../../domain/dto/entities/sync_project_entity.dart';
import 'sync_claude_md_component.dart';
import 'sync_coverage_component.dart';
import '../../../domain/dto/entities/sync_report_entity.dart';
import 'sync_deviation_widget.dart';
import 'sync_refactor_component.dart';

class SyncReportComponent extends StatelessWidget {
  const SyncReportComponent({
    super.key,
    required this.entry,
    required this.report,
    required this.claudeMdDiffController,
    required this.onOpenProject,
    required this.onApplyClaudeMd,
    required this.onDiscardClaudeMd,
  });

  final SyncProjectEntity entry;
  final SyncReportEntity report;
  final MarkdownDiffStore? claudeMdDiffController;
  final VoidCallback onOpenProject;
  final VoidCallback onApplyClaudeMd;
  final VoidCallback onDiscardClaudeMd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final refactor = report.refactor;
    final suggestion = entry.claudeMdSuggestion;
    final diffController = claudeMdDiffController;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (report.deviations.isNotEmpty) ...[
          Text(
            context.l10n.deviations,
            style: theme.textTheme.titleSmall,
          ),

          for (final deviation in report.deviations)
            SyncDeviationWidget(deviation: deviation),
        ],
        if (report.coverage.isNotEmpty)
          SyncCoverageComponent(coverage: report.coverage),
        if (suggestion != null && diffController != null)
          SyncClaudeMdComponent(
            suggestion: suggestion,
            diffController: diffController,
            onApply: onApplyClaudeMd,
            onDiscard: onDiscardClaudeMd,
          ),
        if (refactor != null)
          SyncRefactorComponent(refactor: refactor, report: report),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onOpenProject,
            icon: const Icon(Icons.open_in_new, size: 16),
            label: Text(context.l10n.open_project),
          ),
        ),
      ],
    );
  }
}
