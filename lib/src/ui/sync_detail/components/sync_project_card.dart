import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:markdown_diff/markdown_diff.dart';

import '../../../domain/dto/entities/sync_project_entity.dart';
import '../../../domain/dto/enums/agent_session_status_enum.dart';
import 'sync_agent_status_widget.dart';
import 'sync_report_component.dart';
import 'sync_verdict_widget.dart';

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
  final MarkdownDiffStore? claudeMdDiffController;
  final VoidCallback onApplyClaudeMd;
  final VoidCallback onDiscardClaudeMd;

  @override
  Widget build(BuildContext context) {
    final report = entry.report;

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
            subtitle:
                switch (entry.agentStatus) {
                  final status? when status != AgentSessionStatusEnum.working =>
                    SyncAgentStatusWidget(status: status),
                  _ => null,
                } ??
                (report == null || report.summary.isEmpty
                    ? null
                    : Text(
                        report.summary,
                        maxLines: isExpanded ? null : 2,
                        overflow: isExpanded ? null : TextOverflow.ellipsis,
                      )),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (entry.claudeMdSuggestion?.isPending ?? false)
                  Tooltip(
                    message: context.l10n.claude_md_suggestion_ready,
                    child: const Icon(Icons.description_outlined),
                  ),
                SyncVerdictWidget(
                  report: report,
                  agentStatus: entry.agentStatus,
                ),
                Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
          if (isExpanded && report != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SyncReportComponent(
                entry: entry,
                report: report,
                claudeMdDiffController: claudeMdDiffController,
                onOpenProject: onOpenProject,
                onApplyClaudeMd: onApplyClaudeMd,
                onDiscardClaudeMd: onDiscardClaudeMd,
              ),
            ),
        ],
      ),
    );
  }
}
