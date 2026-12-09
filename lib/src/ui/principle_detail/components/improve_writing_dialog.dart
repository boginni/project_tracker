import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../controllers/improve_writing_store.dart';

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
        final theme = Theme.of(context);
        final textTheme = theme.textTheme;
        const monospace = TextStyle(fontFamily: 'monospace', fontSize: 12.5);

        Widget section(String label, List<String> lines) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(label, style: textTheme.labelLarge),
            for (final line in lines) SelectableText(line, style: monospace),
          ],
        );

        return AlertDialog(
          title: Text(context.l10n.improve_writing),
          content: SizedBox(
            width: 720,
            child: switch ((store.isLoading, store.failure, brief)) {
              (true, _, _) => const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              ),
              (_, final failure?, _) => Text(failure.toString()),
              (_, _, null) => const SizedBox.shrink(),
              (_, _, final brief?) => SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Text(context.l10n.exactly_what_the_agent_is_sent),
                    section(context.l10n.starts_in, [
                      brief.agent.workingDirectory,
                    ]),
                    if (brief.agent.filesLoadedAtStart.isNotEmpty)
                      section(
                        context.l10n.loaded_at_start,
                        brief.agent.filesLoadedAtStart,
                      ),
                    section(
                      context.l10n.told_to_read,
                      brief.agent.filesToldToRead,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 4,
                      children: [
                        Text(
                          context.l10n.instructions,
                          style: textTheme.labelLarge,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: SelectableText(
                              brief.agent.prompt,
                              style: monospace,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ListTile(
                            title: Text(context.l10n.writing_rules),
                            subtitle: Text(brief.writingRulesPath),
                            trailing: Icon(
                              store.isRulesExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                            onTap: onToggleRules,
                          ),
                          if (store.isRulesExpanded)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: MarkdownBody(
                                data: brief.writingRules.isEmpty
                                    ? '—'
                                    : brief.writingRules,
                                selectable: true,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            },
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
