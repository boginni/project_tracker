import 'package:flutter/material.dart';

import '../../../domain/dto/entities/proposal_detail_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';
import '../../../domain/dto/enums/proposal_status_enum.dart';
import 'proposal_document_component.dart';
import 'proposal_fixes_component.dart';
import 'proposal_header_component.dart';

class ProposalDetailSuccessComponent extends StatelessWidget {
  const ProposalDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.selection,
    required this.documentController,
    required this.loadedDocument,
    required this.isEditing,
    required this.isSaving,
    required this.onOpenVersion,
    required this.onAskClaudeToApply,
    required this.onRefineWithClaude,
    required this.onMarkReady,
    required this.onToggleEditing,
    required this.onSave,
    required this.onDiscard,
    required this.onToggleProject,
    required this.onModeChanged,
    required this.onStartAgents,
  });

  final ProposalDetailEntity detail;
  final Map<String, FixModeEnum> selection;
  final TextEditingController documentController;
  final String? loadedDocument;
  final bool isEditing;
  final bool isSaving;
  final ValueSetter<String> onToggleProject;
  final void Function(String name, FixModeEnum mode) onModeChanged;
  final VoidCallback onStartAgents;
  final ValueSetter<String> onOpenVersion;
  final VoidCallback onAskClaudeToApply;
  final VoidCallback onRefineWithClaude;
  final VoidCallback onMarkReady;
  final VoidCallback onToggleEditing;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final proposal = detail.proposal;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverList.list(
            children: [
              ProposalHeaderComponent(
                proposal: proposal,
                onOpenVersion: onOpenVersion,
                onAskClaudeToApply: onAskClaudeToApply,
                onRefineWithClaude: onRefineWithClaude,
                onMarkReady: onMarkReady,
              ),
              const SizedBox(height: 24),
              if (proposal.status != ProposalStatusEnum.draft) ...[
                ProposalFixesComponent(
                  projects: detail.projects,
                  selection: selection,
                  onToggle: onToggleProject,
                  onModeChanged: onModeChanged,
                  onStartAgents: onStartAgents,
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: ProposalDocumentComponent(
            document: proposal.document,
            documentController: documentController,
            loadedDocument: loadedDocument,
            isEditing: isEditing,
            isSaving: isSaving,
            onToggleEditing: onToggleEditing,
            onSave: onSave,
            onDiscard: onDiscard,
          ),
        ),
      ],
    );
  }
}
