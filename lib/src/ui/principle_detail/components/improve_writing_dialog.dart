import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/improve_writing_store.dart';
import 'writing_brief_component.dart';

class ImproveWritingDialog extends StatelessWidget {
  const ImproveWritingDialog({
    super.key,
    required this.store,
    required this.onStart,
    required this.onToggleRules,
  });

  final ImproveWritingStore store;
  final VoidCallback onStart;
  final VoidCallback onToggleRules;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        if (store.isStarted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && (ModalRoute.isCurrentOf(context) ?? false)) {
              Navigator.of(context).pop();
            }
          });
        }

        final brief = store.brief;
        final failure = store.failure;
        final Widget content;

        if (store.isLoading) {
          content = const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (failure != null) {
          content = Text(failure.toString());
        } else if (brief == null) {
          content = const SizedBox.shrink();
        } else {
          content = WritingBriefComponent(
            brief: brief,
            isRulesExpanded: store.isRulesExpanded,
            onToggleRules: onToggleRules,
          );
        }

        return AlertDialog(
          title: Text(context.l10n.improve_writing),
          content: SizedBox(
            width: 720,
            child: content,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton.icon(
              onPressed: brief == null ? null : onStart,
              icon: const Icon(Icons.play_arrow),
              label: Text(context.l10n.start_agent),
            ),
          ],
        );
      },
    );
  }
}
