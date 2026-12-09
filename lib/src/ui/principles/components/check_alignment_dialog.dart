import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../controllers/check_alignment_store.dart';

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
          title: Text(context.l10n.check_alignment),
          content: SizedBox(
            width: 760,
            child: switch ((
              store.isLoading && plan == null,
              store.failure,
              plan,
            )) {
              (true, _, _) => const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              ),
              (_, final failure?, _) => Text(failure.toString()),
              (_, _, null) => const SizedBox.shrink(),
              (_, _, final plan?) => SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: plan.detail.run.setupId,
                      decoration: InputDecoration(
                        labelText: context.l10n.setup,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final setup in plan.setups)
                          DropdownMenuItem(
                            value: setup.id,
                            child: Text(setup.name),
                          ),
                      ],
                      onChanged: store.isLoading
                          ? null
                          : (id) {
                              if (id != null) {
                                onSetupChanged(id);
                              }
                            },
                    ),
                    Text(
                      context.l10n.x_active_principles_are_checked(
                        plan.detail.entries.length,
                      ),
                    ),
                    section(context.l10n.starts_in, [
                      plan.detail.agent.workingDirectory,
                    ]),
                    if (plan.detail.agent.filesLoadedAtStart.isNotEmpty)
                      section(
                        context.l10n.loaded_at_start,
                        plan.detail.agent.filesLoadedAtStart,
                      ),
                    section(
                      context.l10n.told_to_read,
                      plan.detail.agent.filesToldToRead,
                    ),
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
                          plan.detail.agent.prompt,
                          style: monospace,
                        ),
                      ),
                    ),
                    Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ListTile(
                            title: Text(
                              context.l10n.procedure_the_agent_follows,
                            ),
                            subtitle: Text(plan.detail.procedurePath),
                            trailing: Icon(
                              store.isProcedureExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                            onTap: onToggleProcedure,
                          ),
                          if (store.isProcedureExpanded)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: MarkdownBody(
                                data: plan.detail.procedure.isEmpty
                                    ? '—'
                                    : plan.detail.procedure,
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
