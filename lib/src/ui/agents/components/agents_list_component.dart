import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/entities/agent_entity.dart';
import '../controllers/agents_view_mode_enum.dart';
import 'agent_card.dart';
import 'agent_tile.dart';

class AgentsListComponent extends StatelessWidget {
  const AgentsListComponent({
    super.key,
    required this.agents,
    required this.viewMode,
    required this.showLiveTerminals,
    required this.terminalSessionOf,
    required this.isShownInPanel,
    required this.onOpen,
  });

  final List<AgentEntity> agents;
  final AgentsViewModeEnum viewMode;
  final bool showLiveTerminals;
  final TerminalSession? Function(AgentEntity agent) terminalSessionOf;
  final bool Function(TerminalSession session) isShownInPanel;
  final ValueSetter<TerminalSession> onOpen;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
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
                  isShownInPanel: session != null && isShownInPanel(session),
                  onOpen: session == null ? null : () => onOpen(session),
                ),
          ],
        ),
      },
    );
  }
}
