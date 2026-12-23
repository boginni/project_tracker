import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/project_session_entity.dart';
import '../controllers/open_project_store.dart';
import 'agent_status_widget.dart';

/// A card's Chat menu: a new chat, every agent running in the project, then
/// its recent chats.
class ProjectAgentsMenuWidget extends StatelessWidget {
  const ProjectAgentsMenuWidget({
    super.key,
    required this.card,
    required this.agents,
    required this.dockIdOf,
    required this.onOpenAgent,
    required this.onOpen,
    required this.onResume,
    required this.onNewChat,
  });

  final OpenProjectStore card;
  final List<AgentEntity> agents;
  final String? Function(AgentEntity agent) dockIdOf;
  final ValueSetter<String> onOpenAgent;
  final VoidCallback onOpen;
  final ValueSetter<ProjectSessionEntity> onResume;
  final VoidCallback onNewChat;

  static const menuWidth = 400.0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: card,
      builder: (context, child) {
        return MenuAnchor(
          controller: card.menuController,
          onOpen: onOpen,
          menuChildren: [
            MenuItemButton(
              leadingIcon: const Icon(Icons.add_comment_outlined),
              onPressed: onNewChat,
              child: Text(context.l10n.new_chat),
            ),
            const Divider(height: 1),
            if (agents.isNotEmpty) ...[
              _header(context, context.l10n.running_agents),

              for (final agent in agents)
                if (dockIdOf(agent) case final dockId)
                  MenuItemButton(
                    leadingIcon: AgentStatusWidget(
                      status: agent.session.status,
                    ),
                    onPressed: dockId == null
                        ? null
                        : () => onOpenAgent(dockId),
                    child: SizedBox(
                      width: menuWidth,
                      child: Text(
                        dockId == null
                            ? '${agent.session.name} · '
                                  '${context.l10n.outside_the_app}'
                            : agent.session.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),

              const Divider(height: 1),
            ],
            _header(context, context.l10n.recent_chats),
            ..._conversationItems(context),
          ],
          builder: (context, menu, child) {
            return FilledButton.icon(
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              icon: const Icon(Icons.forum_outlined),
              label: Text(context.l10n.chat),
            );
          },
        );
      },
    );
  }

  Widget _header(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Text(title, style: Theme.of(context).textTheme.labelLarge),
    );
  }

  List<Widget> _conversationItems(BuildContext context) {
    final conversations = card.conversations;
    final theme = Theme.of(context);
    final timeFormat = DateFormat.MMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();

    if (conversations == null) {
      return const [
        Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
            width: menuWidth,
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ];
    }

    if (conversations.isEmpty) {
      return [MenuItemButton(child: Text(context.l10n.no_conversations_yet))];
    }

    return [
      for (final conversation in conversations)
        MenuItemButton(
          leadingIcon: Icon(
            conversation.isLive ? Icons.circle : Icons.history,
            size: conversation.isLive ? 10 : 18,
            color: conversation.isLive ? theme.colorScheme.primary : null,
          ),
          onPressed: () => onResume(conversation),
          child: SizedBox(
            width: menuWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  conversation.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  [
                    if (conversation.lastActivityAt case final activityAt?)
                      timeFormat.format(activityAt.toLocal()),
                    if (conversation.isLive) context.l10n.running,
                    if (conversation.contextTokens case final tokens?)
                      context.l10n.x_context(
                        NumberFormat.compact().format(tokens),
                      ),
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
    ];
  }
}
