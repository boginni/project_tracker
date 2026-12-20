import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../agent_chat/controllers/agent_chat_store.dart';

class BroadcastAgentsDialog extends StatelessWidget {
  const BroadcastAgentsDialog({
    super.key,
    required this.chats,
    required this.onOpen,
  });

  final List<AgentChatStore> chats;
  final ValueSetter<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(context.l10n.agents_from_broadcasts),
      content: SizedBox(
        width: 640,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chat = chats[index];

            return ListTile(
              leading: Icon(
                chat.isBusy ? Icons.circle : Icons.circle_outlined,
                size: 12,
                color: chat.isBusy ? colorScheme.primary : colorScheme.outline,
              ),
              title: Text(chat.project?.name ?? chat.title),
              subtitle: Text(
                chat.latestLine,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {
                Navigator.of(context).pop();
                onOpen(chat.id);
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.close),
        ),
      ],
    );
  }
}
