import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/enums/agent_session_status_enum.dart';
import '../../../domain/dto/entities/alignment_detail_entity.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';
import 'alignment_verdict_count_widget.dart';

class AlignmentVerdictsComponent extends StatelessWidget {
  const AlignmentVerdictsComponent({
    super.key,
    required this.detail,
  });

  final AlignmentDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        AlignmentVerdictCountWidget(
          count: detail.countOf(AlignmentVerdictEnum.aligned),
          label: context.l10n.aligned,
          tone: StatusToneEnum.positive,
        ),
        AlignmentVerdictCountWidget(
          count: detail.countOf(AlignmentVerdictEnum.weak),
          label: context.l10n.weak,
          tone: StatusToneEnum.warning,
        ),
        AlignmentVerdictCountWidget(
          count: detail.countOf(AlignmentVerdictEnum.missing),
          label: context.l10n.missing,
          tone: StatusToneEnum.negative,
        ),
        AlignmentVerdictCountWidget(
          count: detail.countOf(AlignmentVerdictEnum.confusing),
          label: context.l10n.confusing,
          tone: StatusToneEnum.warning,
        ),
        AlignmentVerdictCountWidget(
          count: detail.countOf(AlignmentVerdictEnum.misguided),
          label: context.l10n.misguided,
          tone: StatusToneEnum.negative,
        ),
        if (detail.pending > 0 &&
            (detail.agentStatus ?? AgentSessionStatusEnum.working) ==
                AgentSessionStatusEnum.working)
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
    );
  }
}
