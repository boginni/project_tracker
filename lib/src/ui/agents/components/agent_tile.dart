import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../domain/dto/entities/agent_entity.dart';
import 'agent_status_chip.dart';
import 'token_count_text.dart';

class AgentTile extends StatelessWidget {
  const AgentTile({
    super.key,
    required this.agent,
    required this.isInApp,
    required this.onOpen,
  });

  final AgentEntity agent;
  final bool isInApp;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final session = agent.session;
    final time = DateFormat.Hm(
      Localizations.localeOf(context).toLanguageTag(),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onOpen,
        leading: AgentStatusChip(status: session.status),
        title: Text(session.name),
        subtitle: Text(
          [
            p.basename(session.workingDirectory),
            ?agent.model,
            if (agent.lastActivityAt case final last?)
              context.l10n.last_activity_x(time.format(last)),
            if (agent.contextTokens case final tokens?)
              context.l10n.x_context(
                NumberFormat.compact(
                  locale: Localizations.localeOf(context).toLanguageTag(),
                ).format(tokens),
              ),
            if (!isInApp) context.l10n.outside_the_app,
          ].join(' · '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            TokenCountText(
              usage: agent.usage,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (onOpen != null) const Icon(Icons.open_in_new),
          ],
        ),
      ),
    );
  }
}
