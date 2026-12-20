import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class StoryDocumentComponent extends StatelessWidget {
  const StoryDocumentComponent({
    super.key,
    required this.title,
    required this.markdown,
    required this.onOpen,
  });

  final String title;
  final String markdown;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      sliver: SliverToBoxAdapter(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            border: Border.all(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: theme.textTheme.titleMedium),
                    ),
                    IconButton(
                      onPressed: onOpen,
                      icon: const Icon(Icons.open_in_new),
                    ),
                  ],
                ),
                MarkdownBody(data: markdown, selectable: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
