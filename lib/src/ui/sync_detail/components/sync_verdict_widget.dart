import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sync_report_entity.dart';
import '../../../domain/dto/enums/agent_session_status_enum.dart';
import '../../../domain/dto/enums/sync_report_status_enum.dart';
import '../../../domain/dto/enums/sync_verdict_enum.dart';

class SyncVerdictWidget extends StatelessWidget {
  const SyncVerdictWidget({
    super.key,
    required this.report,
    this.agentStatus,
  });

  final SyncReportEntity? report;
  final AgentSessionStatusEnum? agentStatus;

  @override
  Widget build(BuildContext context) {
    final report = this.report;

    final verdictChip = switch (report?.verdict) {
      SyncVerdictEnum.inLine => StatusChipWidget(
        label: context.l10n.in_line,
        tone: StatusToneEnum.positive,
      ),
      SyncVerdictEnum.drifting => StatusChipWidget(
        label: context.l10n.drifting,
        tone: StatusToneEnum.warning,
      ),
      SyncVerdictEnum.outOfLine => StatusChipWidget(
        label: context.l10n.out_of_line,
        tone: StatusToneEnum.negative,
      ),
      null => StatusChipWidget(
        label: context.l10n.done,
        tone: StatusToneEnum.neutral,
      ),
    };

    return switch (report?.status) {
      null || SyncReportStatusEnum.requested
          when agentStatus != null &&
              agentStatus != AgentSessionStatusEnum.working =>
        StatusChipWidget(
          label: switch (agentStatus!) {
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
        ),
      null || SyncReportStatusEnum.requested => StatusChipWidget(
        label: context.l10n.running,
        tone: StatusToneEnum.neutral,
        icon: Icons.hourglass_top,
      ),
      SyncReportStatusEnum.failed => StatusChipWidget(
        label: context.l10n.failed,
        tone: StatusToneEnum.negative,
      ),
      _ => verdictChip,
    };
  }
}
