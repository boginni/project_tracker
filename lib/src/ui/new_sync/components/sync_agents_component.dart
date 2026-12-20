import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_detail_entity.dart';
import 'sync_agent_card.dart';
import 'sync_procedure_card.dart';

class SyncAgentsComponent extends StatelessWidget {
  const SyncAgentsComponent({
    super.key,
    required this.plan,
    required this.expandedAgents,
    required this.isProcedureExpanded,
    required this.onToggleAgent,
    required this.onToggleProcedure,
    required this.onOpenFile,
  });

  final SyncDetailEntity? plan;
  final Set<String> expandedAgents;
  final bool isProcedureExpanded;
  final ValueSetter<String> onToggleAgent;
  final VoidCallback onToggleProcedure;
  final ValueSetter<String> onOpenFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plan = this.plan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          context.l10n.what_each_agent_gets,
          style: theme.textTheme.titleMedium,
        ),
        Text(
          plan == null
              ? context.l10n.pick_projects_to_see_what_each_agent_gets
              : context.l10n.exactly_what_each_agent_is_sent,
          style: theme.textTheme.bodySmall,
        ),
        if (plan != null) ...[
          for (final agent in plan.agents)
            SyncAgentCard(
              agent: agent,
              isExpanded: expandedAgents.contains(agent.target.id),
              onToggleExpanded: () => onToggleAgent(agent.target.id),
              onOpenFile: onOpenFile,
            ),

          SyncProcedureCard(
            procedure: plan.procedure,
            procedurePath: plan.procedurePath,
            isExpanded: isProcedureExpanded,
            onToggleExpanded: onToggleProcedure,
            onOpenFile: () => onOpenFile(plan.procedurePath),
          ),
        ],
      ],
    );
  }
}
