import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/agent_chat_store.dart';

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({super.key, required this.store, required this.onSend});

  final AgentChatStore store;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.enter): onSend,
                  const SingleActivator(LogicalKeyboardKey.numpadEnter): onSend,
                },
                child: TextField(
                  controller: store.inputController,
                  enabled: !store.isClosed,
                  autofocus: true,
                  minLines: 1,
                  maxLines: 8,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: context.l10n.message_the_agent_hint,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.send,
              onPressed: store.isClosed ? null : onSend,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
