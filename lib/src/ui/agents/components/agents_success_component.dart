import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/agents_overview_entity.dart';
import '../../terminal/controllers/terminal_session.dart';
import '../controllers/agents_view_mode_enum.dart';
import 'agent_card.dart';
import 'agent_tile.dart';
import 'usage_summary_component.dart';

class AgentsSuccessComponent extends StatelessWidget {
  const AgentsSuccessComponent({
    super.key,
    required this.overview,
    required this.viewMode,
    required this.showLiveTerminals,
    required this.terminalSessionOf,
    required this.isShownInPanel,
    required this.onOpen,
  });

  final AgentsOverviewEntity overview;
  final AgentsViewModeEnum viewMode;
  final bool showLiveTerminals;
  final TerminalSession? Function(AgentEntity agent) terminalSessionOf;
  final bool Function(TerminalSession session) isShownInPanel;
  final ValueSetter<TerminalSession> onOpen;

  @override
  Widget build(BuildContext context) {
    final agents = overview.agents;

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
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: switch (viewMode) {
              AgentsViewModeEnum.list => SliverList.list(
                children: [
                  for (final agent in agents)
                    if (terminalSessionOf(agent) case final session)
                      AgentTile(
                        agent: agent,
                        isInApp: session != null,
                        onOpen: session == null ? null : () => onOpen(session),
                      ),
                ],
              ),
              AgentsViewModeEnum.grid => SliverGrid.extent(
                maxCrossAxisExtent: 720,
                childAspectRatio: 1.5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final agent in agents)
                    if (terminalSessionOf(agent) case final session)
                      AgentCard(
                        agent: agent,
                        session: showLiveTerminals ? session : null,
                        isShownInPanel:
                            session != null && isShownInPanel(session),
                        onOpen: session == null ? null : () => onOpen(session),
                      ),
                ],
              ),
            },
          ),
      ],
    );
  }
}
