import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';
import '../controllers/setup_step_store.dart';
import 'setup_step_tile.dart';

/// The commands that set a project up, in the order they run.
class SetupStepsDialog extends StatelessWidget {
  const SetupStepsDialog({
    super.key,
    required this.card,
    required this.onAdd,
    required this.onRemove,
    required this.onReorder,
    required this.onUseDefaults,
    required this.onSave,
  });

  final OpenProjectStore card;
  final VoidCallback onAdd;
  final ValueSetter<SetupStepStore> onRemove;
  final void Function(int oldIndex, int newIndex) onReorder;
  final VoidCallback onUseDefaults;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = card.setupStepsEditor;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final rows = store.rows;
        final isBusy = store.isBusy;

        return AlertDialog(
          title: Text('${card.project.name} · ${l10n.setup_steps}'),
          content: SizedBox(
            width: 760,
            height: 440,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  l10n.setup_steps_run_in_order_message,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (isBusy) const LinearProgressIndicator(),
                Expanded(
                  child: rows.isEmpty
                      ? Center(
                          child: Text(isBusy ? '' : l10n.no_setup_steps_yet),
                        )
                      : ReorderableListView.builder(
                          buildDefaultDragHandles: false,
                          itemCount: rows.length,
                          onReorderItem: onReorder,
                          itemBuilder: (context, index) {
                            final row = rows[index];

                            return SetupStepTile(
                              key: ObjectKey(row),
                              row: row,
                              index: index,
                              onRemove: () => onRemove(row),
                            );
                          },
                        ),
                ),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: isBusy ? null : onAdd,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.add_step),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: isBusy ? null : onUseDefaults,
                      icon: const Icon(Icons.restart_alt),
                      label: Text(l10n.use_the_default_steps),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
            ListenableBuilder(
              listenable: store.editsListenable,
              builder: (context, child) {
                final canSave = store.hasChanges && store.isBusy == false;

                return FilledButton(
                  onPressed: canSave ? onSave : null,
                  child: Text(l10n.save),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
