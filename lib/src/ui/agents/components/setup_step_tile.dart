import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/setup_step_store.dart';

class SetupStepTile extends StatelessWidget {
  const SetupStepTile({
    super.key,
    required this.row,
    required this.index,
    required this.onRemove,
  });

  final SetupStepStore row;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        spacing: 8,
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Tooltip(
              message: l10n.drag_to_reorder,
              child: const MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: Icon(Icons.drag_indicator, size: 18),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: TextField(
              controller: row.commandController,
              decoration: InputDecoration(
                isDense: true,
                labelText: l10n.command,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: TextField(
              controller: row.folderController,
              decoration: InputDecoration(
                isDense: true,
                labelText: l10n.working_directory,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.delete,
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
