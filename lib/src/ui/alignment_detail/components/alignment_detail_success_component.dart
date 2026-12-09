import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/alignment_detail_entity.dart';
import '../../../domain/dto/entities/alignment_entry_entity.dart';
import '../../../domain/dto/enums/alignment_result_status_enum.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';
import 'alignment_agent_card.dart';
import 'alignment_entry_card.dart';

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

  static int _rank(AlignmentEntryEntity entry) {
    final result = entry.result;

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
      ..sort((a, b) => _rank(a).compareTo(_rank(b)));

    Widget count(
      AlignmentVerdictEnum verdict,
      String label,
      StatusToneEnum tone,
    ) {
      final value = detail.countOf(verdict);

      return StatusChipWidget(
        label: '$value $label',
        tone: value == 0 ? StatusToneEnum.neutral : tone,
      );
    }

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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  count(
                    AlignmentVerdictEnum.aligned,
                    context.l10n.aligned,
                    StatusToneEnum.positive,
                  ),
                  count(
                    AlignmentVerdictEnum.weak,
                    context.l10n.weak,
                    StatusToneEnum.warning,
                  ),
                  count(
                    AlignmentVerdictEnum.missing,
                    context.l10n.missing,
                    StatusToneEnum.negative,
                  ),
                  count(
                    AlignmentVerdictEnum.confusing,
                    context.l10n.confusing,
                    StatusToneEnum.warning,
                  ),
                  count(
                    AlignmentVerdictEnum.misguided,
                    context.l10n.misguided,
                    StatusToneEnum.negative,
                  ),
                  if (detail.pending > 0)
                    StatusChipWidget(
                      label: '${detail.pending} ${context.l10n.checking}',
                      tone: StatusToneEnum.neutral,
                      icon: Icons.hourglass_empty,
                    ),
                  if (detail.failed > 0)
                    StatusChipWidget(
                      label: '${detail.failed} ${context.l10n.failed}',
                      tone: StatusToneEnum.negative,
                    ),
                ],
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
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final entry = entries[index];

              return AlignmentEntryCard(
                key: ValueKey(entry.principleId),
                entry: entry,
                isExpanded: expandedPrinciples.contains(entry.principleId),
                onToggle: () => onTogglePrinciple(entry.principleId),
                onOpenPrinciple: () => onOpenPrinciple(entry.principleId),
              );
            },
          ),
        ),
      ],
    );
  }
}
