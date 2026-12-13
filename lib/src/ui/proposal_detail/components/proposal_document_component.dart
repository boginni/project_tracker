import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../formats/markdown_blocks_format.dart';
import 'proposal_toolbar_component.dart';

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
    final styleSheet = MarkdownStyleSheet.fromTheme(theme).copyWith(
      code: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
    );

    return DecoratedSliver(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      sliver: SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: ListenableBuilder(
          listenable: documentController,
          builder: (context, child) {
            final hasUnsavedChanges =
                loadedDocument != null &&
                documentController.text != loadedDocument;
            final blocks = isEditing
                ? const <String>[]
                : const MarkdownBlocksFormat().split(
                    hasUnsavedChanges ? documentController.text : document,
                  );

            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ProposalToolbarComponent(
                      isEditing: isEditing,
                      isSaving: isSaving,
                      hasUnsavedChanges: hasUnsavedChanges,
                      onToggleEditing: onToggleEditing,
                      onSave: onSave,
                      onDiscard: onDiscard,
                    ),
                  ),
                ),
                if (isEditing)
                  SliverToBoxAdapter(
                    child: TextField(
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
                    ),
                  )
                else
                  SliverList.builder(
                    itemCount: blocks.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: MarkdownBody(
                          data: blocks[index],
                          selectable: true,
                          styleSheet: styleSheet,
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
