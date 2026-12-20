import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/check_alignment_store.dart';
import 'alignment_plan_component.dart';

class CheckAlignmentDialog extends StatelessWidget {
  const CheckAlignmentDialog({
    super.key,
    required this.store,
    required this.onSetupChanged,
    required this.onToggleProcedure,
    required this.onStart,
  });

  final CheckAlignmentStore store;
  final ValueSetter<String> onSetupChanged;
  final VoidCallback onToggleProcedure;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        if (store.startedId case final id?) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && (ModalRoute.isCurrentOf(context) ?? false)) {
              Navigator.of(context).pop(id);
            }
          });
        }

        final plan = store.plan;
        final failure = store.failure;
        final Widget content;

        if (store.isLoading && plan == null) {
          content = const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (failure != null) {
          content = Text(failure.toString());
        } else if (plan == null) {
          content = const SizedBox.shrink();
        } else {
          content = AlignmentPlanComponent(
            plan: plan,
            isLoading: store.isLoading,
            isProcedureExpanded: store.isProcedureExpanded,
            onSetupChanged: onSetupChanged,
            onToggleProcedure: onToggleProcedure,
          );
        }

        return AlertDialog(
          title: Text(context.l10n.check_alignment),
          content: SizedBox(
            width: 760,
            child: content,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton.icon(
              onPressed: plan == null || store.isStarting || store.isLoading
                  ? null
                  : onStart,
              icon: const Icon(Icons.play_arrow),
              label: Text(context.l10n.start_agent),
            ),
          ],
        );
      },
    );
  }
}
