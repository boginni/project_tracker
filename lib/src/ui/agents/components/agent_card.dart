import 'package:app_l10n/app_l10n.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../domain/dto/entities/agent_entity.dart';
import '../../terminal/components/terminal_pane_labels_builder.dart';
import 'agent_status_widget.dart';
import 'token_count_widget.dart';

class AgentCard extends StatelessWidget {
  const AgentCard({
    super.key,
    required this.agent,
    required this.session,
    required this.isInApp,
    required this.isShownInPanel,
    required this.onOpen,
  });

  final AgentEntity agent;
  final TerminalSession? session;
  final bool isInApp;
  final bool isShownInPanel;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final session = this.session;
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            dense: true,
            leading: AgentStatusWidget(status: agent.session.status),
            title: Text(agent.session.name, overflow: TextOverflow.ellipsis),
            subtitle: Text(p.basename(agent.session.workingDirectory)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                if (agent.contextTokens case final tokens?)
                  Tooltip(
                    message: context.l10n.context_size_of_the_last_request,
                    child: Text(
                      context.l10n.x_context(
                        NumberFormat.compact(
                          locale: Localizations.localeOf(
                            context,
                          ).toLanguageTag(),
                        ).format(tokens),
                      ),
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                TokenCountWidget(usage: agent.usage),
                if (onOpen != null)
                  IconButton(
                    tooltip: context.l10n.open_in_panel,
                    onPressed: onOpen,
                    icon: const Icon(Icons.open_in_new),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: !isInApp || isShownInPanel
                ? Center(
                    child: Text(
                      isInApp
                          ? context.l10n.shown_in_the_panel
                          : context.l10n.outside_the_app,
                      style: theme.textTheme.bodySmall,
                    ),
                  )
                : session == null
                ? Center(
                    child: OutlinedButton.icon(
                      onPressed: onOpen,
                      icon: const Icon(Icons.open_in_new),
                      label: Text(context.l10n.open_in_panel),
                    ),
                  )
                : TerminalPaneView(
                    session: session,
                    key: ValueKey(session.id),
                    padding: const EdgeInsets.all(4),
                    textStyle: const TerminalStyle(fontSize: 11),
                    labels: terminalPaneLabels(context),
                  ),
          ),
        ],
      ),
    );
  }
}
