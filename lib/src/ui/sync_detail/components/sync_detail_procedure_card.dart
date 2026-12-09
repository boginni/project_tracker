import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class SyncDetailProcedureCard extends StatelessWidget {
  const SyncDetailProcedureCard({
    super.key,
    required this.procedure,
    required this.procedurePath,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onOpenFile,
  });

  final String procedure;
  final String procedurePath;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onOpenFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            onTap: onToggleExpanded,
            leading: const Icon(Icons.description_outlined),
            title: Text(context.l10n.procedure_every_agent_follows),
            subtitle: Text(
              procedurePath,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: context.l10n.open_file,
                  onPressed: onOpenFile,
                  icon: const Icon(Icons.open_in_new),
                ),
                Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: MarkdownBody(
                data: procedure,
                selectable: true,
                styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                  code: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
