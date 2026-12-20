import 'package:flutter/material.dart';

import '../session/terminal_session.dart';
import 'terminal_pane_labels_entity.dart';

class JumpToBottomButton extends StatelessWidget {
  const JumpToBottomButton({
    super.key,
    required this.session,
    required this.labels,
  });

  final TerminalSession session;
  final TerminalPaneLabelsEntity labels;

  @override
  Widget build(BuildContext context) {
    final scrollController = session.scrollController;

    return ListenableBuilder(
      listenable: scrollController,
      builder: (context, child) {
        final isScrolledUp =
            scrollController.hasClients &&
            scrollController.position.hasContentDimensions &&
            !session.terminal.isUsingAltBuffer &&
            scrollController.position.maxScrollExtent -
                    scrollController.position.pixels >
                48;

        if (isScrolledUp == false) {
          return const SizedBox.shrink();
        }

        return FloatingActionButton.small(
          tooltip: labels.jumpToBottom,
          onPressed: session.scrollToBottom,
          child: const Icon(Icons.vertical_align_bottom),
        );
      },
    );
  }
}
