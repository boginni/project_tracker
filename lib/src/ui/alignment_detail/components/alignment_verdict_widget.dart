import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/agent_session_status_enum.dart';
import '../../../domain/dto/entities/alignment_result_entity.dart';
import '../../../domain/dto/enums/alignment_result_status_enum.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';

class AlignmentVerdictWidget extends StatelessWidget {
  const AlignmentVerdictWidget({
    super.key,
    required this.result,
    this.agentStatus,
  });

  final AlignmentResultEntity? result;
  final AgentSessionStatusEnum? agentStatus;

  @override
  Widget build(BuildContext context) {
    final result = this.result;

    final agentStatus = this.agentStatus;
    final isPending =
        result == null || result.status == AlignmentResultStatusEnum.requested;

    if (isPending &&
        agentStatus != null &&
        agentStatus != AgentSessionStatusEnum.working) {
      return StatusChipWidget(
        label: switch (agentStatus) {
          AgentSessionStatusEnum.waiting => context.l10n.waiting,
          AgentSessionStatusEnum.ended => context.l10n.agent_stopped,
          AgentSessionStatusEnum.neverStarted => context.l10n.never_started,
          AgentSessionStatusEnum.untracked ||
          AgentSessionStatusEnum.working => context.l10n.not_running,
        },
        tone: agentStatus == AgentSessionStatusEnum.waiting
            ? StatusToneEnum.warning
            : StatusToneEnum.negative,
        icon: agentStatus == AgentSessionStatusEnum.waiting
            ? Icons.pause_circle_outline
            : Icons.error_outline,
      );
    }

    if (result == null ||
        result.status == AlignmentResultStatusEnum.requested) {
      return StatusChipWidget(
        label: context.l10n.checking,
        tone: StatusToneEnum.neutral,
        icon: Icons.hourglass_empty,
      );
    }

    if (result.status == AlignmentResultStatusEnum.failed) {
      return StatusChipWidget(
        label: context.l10n.failed,
        tone: StatusToneEnum.negative,
        icon: Icons.error_outline,
      );
    }

    return switch (result.verdict) {
      AlignmentVerdictEnum.aligned => StatusChipWidget(
        label: context.l10n.aligned,
        tone: StatusToneEnum.positive,
        icon: Icons.check,
      ),
      AlignmentVerdictEnum.weak => StatusChipWidget(
        label: context.l10n.weak,
        tone: StatusToneEnum.warning,
        icon: Icons.trending_down,
      ),
      AlignmentVerdictEnum.missing => StatusChipWidget(
        label: context.l10n.missing,
        tone: StatusToneEnum.negative,
        icon: Icons.remove_circle_outline,
      ),
      AlignmentVerdictEnum.confusing => StatusChipWidget(
        label: context.l10n.confusing,
        tone: StatusToneEnum.warning,
        icon: Icons.help_outline,
      ),
      AlignmentVerdictEnum.misguided => StatusChipWidget(
        label: context.l10n.misguided,
        tone: StatusToneEnum.negative,
        icon: Icons.wrong_location_outlined,
      ),
      null => StatusChipWidget(
        label: context.l10n.done,
        tone: StatusToneEnum.neutral,
      ),
    };
  }
}
