import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class ProposalDocumentComponent extends StatelessWidget {
  const ProposalDocumentComponent({
    super.key,
    required this.document,
    required this.documentController,
    required this.loadedDocument,
    required this.isEditing,
    required this.isSaving,
    required this.onToggleEditing,
    required this.onSave,
    required this.onDiscard,
  });

  final String document;
  final TextEditingController documentController;
  final String? loadedDocument;
  final bool isEditing;
  final bool isSaving;
  final VoidCallback onToggleEditing;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListenableBuilder(
          listenable: documentController,
          builder: (context, child) {
            final hasUnsavedChanges =
                loadedDocument != null &&
                documentController.text != loadedDocument;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.visibility_outlined),
                          label: Text(context.l10n.preview),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(context.l10n.edit),
                        ),
                      ],
                      selected: {isEditing},
                      onSelectionChanged: (_) => onToggleEditing(),
                    ),
                    if (hasUnsavedChanges)
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            context.l10n.unsaved_changes,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.tertiary,
                            ),
                          ),
                          TextButton(
                            onPressed: isSaving ? null : onDiscard,
                            child: Text(context.l10n.discard),
                          ),
                          FilledButton.icon(
                            onPressed: isSaving ? null : onSave,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(context.l10n.save),
                          ),
                        ],
                      ),
                  ],
                ),
                if (isEditing)
                  TextField(
                    controller: documentController,
                    maxLines: null,
                    minLines: 18,
                    keyboardType: TextInputType.multiline,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: context.l10n.write_the_idea_in_your_own_words,
                      hintMaxLines: 6,
                    ),
                  )
                else
                  MarkdownBody(
                    data: hasUnsavedChanges
                        ? documentController.text
                        : document,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                      code: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
