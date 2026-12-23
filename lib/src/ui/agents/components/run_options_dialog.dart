import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/run_option_kind_enum.dart';
import '../controllers/open_project_store.dart';
import 'run_option_editor_widget.dart';
import 'run_options_list_widget.dart';

/// A project's run options, like Android Studio's: names on the side, the chosen one's fields beside them.
class RunOptionsDialog extends StatelessWidget {
  const RunOptionsDialog({
    super.key,
    required this.card,
    required this.onSelect,
    required this.onAdd,
    required this.onDelete,
    required this.onDuplicate,
    required this.onReorder,
    required this.onSave,
    required this.onPickEntryPoint,
    required this.onPickEnvFile,
    required this.onPickWorkingDirectory,
    required this.onToggleMember,
  });

  final OpenProjectStore card;
  final ValueSetter<int> onSelect;
  final void Function(RunOptionKindEnum kind, String defaultName) onAdd;
  final VoidCallback onDelete;
  final void Function(int index, String copyName) onDuplicate;
  final void Function(bool isGroup, int oldIndex, int newIndex) onReorder;
  final VoidCallback onSave;
  final VoidCallback onPickEntryPoint;
  final VoidCallback onPickEnvFile;
  final VoidCallback onPickWorkingDirectory;
  final ValueSetter<String> onToggleMember;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = card.runOptionsEditor;

    return AlertDialog(
      title: Text('${card.project.name} · ${l10n.run_options}'),
      contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
      content: SizedBox(
        width: 1000,
        height: 600,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, child) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 240,
                  child: RunOptionsListWidget(
                    store: store,
                    onSelect: onSelect,
                    onAdd: onAdd,
                    onDelete: onDelete,
                    onDuplicate: onDuplicate,
                    onReorder: onReorder,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: RunOptionEditorWidget(
                    store: store,
                    onPickEntryPoint: onPickEntryPoint,
                    onPickEnvFile: onPickEnvFile,
                    onPickWorkingDirectory: onPickWorkingDirectory,
                    onToggleMember: onToggleMember,
                  ),
                ),
              ],
            );
          },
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
            final canSave = store.hasChanges && store.isSaving == false;

            return FilledButton(
              onPressed: canSave ? onSave : null,
              child: Text(l10n.save),
            );
          },
        ),
      ],
    );
  }
}
