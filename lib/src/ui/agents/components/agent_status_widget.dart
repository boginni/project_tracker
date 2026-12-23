import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:feature_agent/feature_agent.dart';

class AgentStatusWidget extends StatelessWidget {
  const AgentStatusWidget({
    super.key,
    required this.status,
  });

  final LiveAgentSessionStatusEnum status;

  @override
  Widget build(BuildContext context) {
    return StatusChipWidget(
      label: switch (status) {
        LiveAgentSessionStatusEnum.busy => context.l10n.busy,
        LiveAgentSessionStatusEnum.waiting => context.l10n.waiting,
        LiveAgentSessionStatusEnum.idle => context.l10n.idle,
        LiveAgentSessionStatusEnum.unknown => context.l10n.unknown,
      },
      tone: switch (status) {
        LiveAgentSessionStatusEnum.busy => StatusToneEnum.positive,
        LiveAgentSessionStatusEnum.waiting => StatusToneEnum.warning,
        LiveAgentSessionStatusEnum.idle => StatusToneEnum.neutral,
        LiveAgentSessionStatusEnum.unknown => StatusToneEnum.neutral,
      },
    );
  }
}
