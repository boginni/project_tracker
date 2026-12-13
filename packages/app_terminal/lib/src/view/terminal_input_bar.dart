import 'package:flutter/material.dart';

import '../session/terminal_session.dart';
import 'terminal_pane_labels_entity.dart';

class TerminalInputBar extends StatelessWidget {
  const TerminalInputBar({
    super.key,
    required this.session,
    required this.labels,
    required this.autofocus,
  });

  final TerminalSession session;
  final TerminalPaneLabelsEntity labels;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: session.inputController,
                focusNode: session.inputFocusNode,
                autofocus: autofocus,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: labels.typeAndPressEnter,
                ),
              ),
            ),
            IconButton(
              tooltip: labels.send,
              onPressed: session.sendInput,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
