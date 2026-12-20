import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import 'sync_detail_agent_card.dart';
import 'sync_detail_procedure_card.dart';

class SyncDetailAgentsComponent extends StatelessWidget {
  const SyncDetailAgentsComponent({
    super.key,
    required this.detail,
    required this.expandedAgents,
    required this.isProcedureExpanded,
    required this.onToggleAgent,
    required this.onToggleProcedure,
    required this.onOpenFile,
  });

  final SyncDetailEntity detail;
  final Set<String> expandedAgents;
  final bool isProcedureExpanded;
  final ValueSetter<String> onToggleAgent;
  final VoidCallback onToggleProcedure;
  final ValueSetter<String> onOpenFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          context.l10n.what_each_agent_gets,
          style: theme.textTheme.titleMedium,
        ),
        Text(
          context.l10n.exactly_what_each_agent_is_sent,
          style: theme.textTheme.bodySmall,
        ),

        for (final agent in detail.agents)
          SyncDetailAgentCard(
            agent: agent,
            isExpanded: expandedAgents.contains(agent.target.id),
            onToggleExpanded: () => onToggleAgent(agent.target.id),
            onOpenFile: onOpenFile,
          ),

        SyncDetailProcedureCard(
          procedure: detail.procedure,
          procedurePath: detail.procedurePath,
          isExpanded: isProcedureExpanded,
          onToggleExpanded: onToggleProcedure,
          onOpenFile: () => onOpenFile(detail.procedurePath),
        ),
      ],
    );
  }
}
