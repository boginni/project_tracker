import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/token_usage_entity.dart';
import '../../../domain/dto/entities/usage_summary_entity.dart';
import '../../../domain/dto/enums/claude_session_status_enum.dart';
import 'token_count_text.dart';

class UsageSummaryComponent extends StatelessWidget {
  const UsageSummaryComponent({
    super.key,
    required this.summary,
    required this.agents,
  });

  final UsageSummaryEntity summary;
  final List<AgentEntity> agents;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat.Hm(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final window = summary.currentWindow;
    final busy = agents
        .where((agent) => agent.session.status == ClaudeSessionStatusEnum.busy)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _UsageCard(
              label: window == null
                  ? context.l10n.no_active_window
                  : context.l10n.window_x_to_y(
                      time.format(window.start),
                      time.format(window.end),
                    ),
              usage: window?.usage ?? TokenUsageEntity.zero,
              emphasized: true,
            ),
            _UsageCard(
              label: context.l10n.last_hour,
              usage: summary.lastHour,
            ),
            _UsageCard(label: context.l10n.today, usage: summary.today),
            _UsageCard(
              label: context.l10n.last_7_days,
              usage: summary.lastSevenDays,
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      context.l10n.live_sessions,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      context.l10n.x_busy_of_y(busy, agents.length),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Text(
          context.l10n.estimated_from_local_transcripts_message,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _UsageCard extends StatelessWidget {
  const _UsageCard({
    required this.label,
    required this.usage,
    this.emphasized = false,
  });

  final String label;
  final TokenUsageEntity usage;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: emphasized ? theme.colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(label, style: theme.textTheme.labelMedium),
            TokenCountText(usage: usage, style: theme.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
