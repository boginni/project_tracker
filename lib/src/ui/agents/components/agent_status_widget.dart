import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/claude_session_status_enum.dart';

class AgentStatusWidget extends StatelessWidget {
  const AgentStatusWidget({
    super.key,
    required this.status,
  });

  final ClaudeSessionStatusEnum status;

  @override
  Widget build(BuildContext context) {
    return StatusChipWidget(
      label: switch (status) {
        ClaudeSessionStatusEnum.busy => context.l10n.busy,
        ClaudeSessionStatusEnum.waiting => context.l10n.waiting,
        ClaudeSessionStatusEnum.idle => context.l10n.idle,
        ClaudeSessionStatusEnum.unknown => context.l10n.unknown,
      },
      tone: switch (status) {
        ClaudeSessionStatusEnum.busy => StatusToneEnum.positive,
        ClaudeSessionStatusEnum.waiting => StatusToneEnum.warning,
        ClaudeSessionStatusEnum.idle => StatusToneEnum.neutral,
        ClaudeSessionStatusEnum.unknown => StatusToneEnum.neutral,
      },
    );
  }
}
