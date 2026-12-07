import 'package:flutter/material.dart';

import '../../../domain/dto/entities/proposal_detail_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';
import 'proposal_fixes_component.dart';
import 'proposal_header_component.dart';

class ProposalDetailSuccessComponent extends StatelessWidget {
  const ProposalDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.selection,
    required this.onOpenRule,
    required this.onOpenVersion,
    required this.onAskClaudeToApply,
    required this.onToggleProject,
    required this.onModeChanged,
    required this.onStartAgents,
  });

  final ProposalDetailEntity detail;
  final Map<String, FixModeEnum> selection;
  final ValueSetter<String> onToggleProject;
  final void Function(String name, FixModeEnum mode) onModeChanged;
  final VoidCallback onStartAgents;
  final ValueSetter<String> onOpenRule;
  final ValueSetter<String> onOpenVersion;
  final VoidCallback onAskClaudeToApply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final proposal = detail.proposal;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProposalHeaderComponent(
          proposal: proposal,
          onOpenRule: onOpenRule,
          onOpenVersion: onOpenVersion,
          onAskClaudeToApply: onAskClaudeToApply,
        ),
        const SizedBox(height: 24),
        ProposalFixesComponent(
          projects: detail.projects,
          selection: selection,
          onToggle: onToggleProject,
          onModeChanged: onModeChanged,
          onStartAgents: onStartAgents,
        ),
        const SizedBox(height: 24),
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            border: Border.all(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              proposal.document,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
