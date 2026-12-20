import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/enums/agent_session_status_enum.dart';
import '../../../domain/dto/entities/alignment_detail_entity.dart';
import '../../../domain/dto/entities/alignment_entry_entity.dart';
import '../../../domain/dto/enums/alignment_result_status_enum.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';
import 'alignment_agent_card.dart';
import 'alignment_agent_status_widget.dart';
import 'alignment_entry_card.dart';
import 'alignment_verdicts_component.dart';

class AlignmentDetailSuccessComponent extends StatelessWidget {
  const AlignmentDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.expandedPrinciples,
    required this.isAgentExpanded,
    required this.isProcedureExpanded,
    required this.onTogglePrinciple,
    required this.onToggleAgent,
    required this.onToggleProcedure,
    required this.onOpenPrinciple,
  });

  final AlignmentDetailEntity detail;
  final Set<String> expandedPrinciples;
  final bool isAgentExpanded;
  final bool isProcedureExpanded;
  final ValueSetter<String> onTogglePrinciple;
  final VoidCallback onToggleAgent;
  final VoidCallback onToggleProcedure;
  final ValueSetter<String> onOpenPrinciple;

  static int _rankOf(AlignmentEntryEntity alignmentEntry) {
    final result = alignmentEntry.result;

    if (result == null ||
        result.status == AlignmentResultStatusEnum.requested) {
      return 6;
    }

    if (result.status == AlignmentResultStatusEnum.failed) {
      return 5;
    }

    return switch (result.verdict) {
      AlignmentVerdictEnum.misguided => 0,
      AlignmentVerdictEnum.missing => 1,
      AlignmentVerdictEnum.confusing => 2,
      AlignmentVerdictEnum.weak => 3,
      AlignmentVerdictEnum.aligned || null => 4,
    };
  }

  @override
  Widget build(BuildContext context) {
    final run = detail.run;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final entries = [...detail.entries]
      ..sort(
        (entry, otherEntry) => _rankOf(entry).compareTo(_rankOf(otherEntry)),
      );

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.list(
            children: [
              Text(run.id, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              SelectableText(
                context.l10n.claude_md_under_test_x(run.claudeMdPath),
              ),
              if (run.createdAt case final createdAt?)
                Text(
                  DateFormat.yMMMd(locale).add_Hm().format(createdAt),
                  style: textTheme.bodySmall,
                ),
              const SizedBox(height: 12),
              AlignmentVerdictsComponent(detail: detail),
              if (detail.pending > 0)
                if (detail.agentStatus case final status?
                    when status != AgentSessionStatusEnum.working)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: AlignmentAgentStatusWidget(status: status),
                  ),
              const SizedBox(height: 16),
              AlignmentAgentCard(
                detail: detail,
                isAgentExpanded: isAgentExpanded,
                isProcedureExpanded: isProcedureExpanded,
                onToggleAgent: onToggleAgent,
                onToggleProcedure: onToggleProcedure,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverList.separated(
            itemCount: entries.length,
            separatorBuilder: (context, index) {
              return const SizedBox(height: 8);
            },
            itemBuilder: (context, index) {
              final alignmentEntry = entries[index];

              return AlignmentEntryCard(
                key: ValueKey(alignmentEntry.principleId),
                entry: alignmentEntry,
                agentStatus: detail.agentStatus,
                isExpanded: expandedPrinciples.contains(
                  alignmentEntry.principleId,
                ),
                onToggle: () => onTogglePrinciple(alignmentEntry.principleId),
                onOpenPrinciple: () =>
                    onOpenPrinciple(alignmentEntry.principleId),
              );
            },
          ),
        ),
      ],
    );
  }
}
