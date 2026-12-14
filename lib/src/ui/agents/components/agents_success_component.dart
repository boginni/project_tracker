import 'package:app_terminal/app_terminal.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/agents_overview_entity.dart';
import '../controllers/agents_view_mode_enum.dart';
import 'agents_list_component.dart';
import 'usage_summary_component.dart';

class AgentsSuccessComponent extends StatelessWidget {
  const AgentsSuccessComponent({
    super.key,
    required this.overview,
    required this.viewMode,
    required this.showLiveTerminals,
    required this.terminalSessionOf,
    required this.dockIdOf,
    required this.isShownInPanel,
    required this.onOpen,
  });

  final AgentsOverviewEntity overview;
  final AgentsViewModeEnum viewMode;
  final bool showLiveTerminals;
  final TerminalSession? Function(AgentEntity agent) terminalSessionOf;
  final String? Function(AgentEntity agent) dockIdOf;
  final bool Function(String dockId) isShownInPanel;
  final ValueSetter<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final agents = overview.agents;
    final working = [
      for (final agent in agents)
        if (!agent.isIdle) agent,
    ];
    final idle = [
      for (final agent in agents)
        if (agent.isIdle) agent,
    ];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: UsageSummaryComponent(
              summary: overview.summary,
              agents: agents,
            ),
          ),
        ),
        if (agents.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(context.l10n.no_live_claude_sessions)),
          )
        else ...[
          AgentsListComponent(
            agents: working,
            viewMode: viewMode,
            showLiveTerminals: showLiveTerminals,
            terminalSessionOf: terminalSessionOf,
            dockIdOf: dockIdOf,
            isShownInPanel: isShownInPanel,
            onOpen: onOpen,
          ),
          if (idle.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  spacing: 12,
                  children: [
                    Text(
                      context.l10n.idle,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
              ),
            ),
            AgentsListComponent(
              agents: idle,
              viewMode: viewMode,
              showLiveTerminals: showLiveTerminals,
              terminalSessionOf: terminalSessionOf,
              dockIdOf: dockIdOf,
              isShownInPanel: isShownInPanel,
              onOpen: onOpen,
            ),
          ],
        ],
      ],
    );
  }
}
