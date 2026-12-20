import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import '../../../domain/dto/entities/token_usage_entity.dart';
import '../../../domain/dto/entities/usage_summary_entity.dart';
import '../../../domain/dto/enums/claude_session_status_enum.dart';
import 'usage_card.dart';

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
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.Hm(locale);
    final count = NumberFormat.compact(locale: locale);
    final window = summary.currentWindow;
    final busy = agents
        .where((agent) => agent.session.status == ClaudeSessionStatusEnum.busy)
        .length;

    UsageCard usageCard(
      String label,
      TokenUsageEntity usage, {
      String? footnoteStart,
      bool isEmphasized = false,
    }) {
      return UsageCard(
        label: label,
        value: count.format(usage.total),
        valueTooltip: l10n.input_x_cache_write_y_cache_read_z_output_w(
          count.format(usage.input),
          count.format(usage.cacheCreation),
          count.format(usage.cacheRead),
          count.format(usage.output),
        ),
        footnote: [
          ?footnoteStart,
          l10n.x_output(count.format(usage.output)),
        ].join(' · '),
        isEmphasized: isEmphasized,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            usageCard(
              window == null ? l10n.no_active_window : l10n.five_hour_window,
              window?.usage ?? TokenUsageEntity.zero,
              footnoteStart: window == null
                  ? null
                  : l10n.x_to_y(
                      time.format(window.start),
                      time.format(window.end),
                    ),
              isEmphasized: true,
            ),
            usageCard(l10n.last_hour, summary.lastHour),
            usageCard(l10n.today, summary.today),
            usageCard(l10n.last_7_days, summary.lastSevenDays),
            UsageCard(
              label: l10n.live_sessions,
              value: l10n.x_busy_of_y(busy, agents.length),
            ),
          ],
        ),
        Text(
          l10n.estimated_from_local_transcripts_message,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
