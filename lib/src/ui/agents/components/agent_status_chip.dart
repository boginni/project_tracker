import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/claude_session_status_enum.dart';

class AgentStatusChip extends StatelessWidget {
  const AgentStatusChip({
    super.key,
    required this.status,
  });

  final ClaudeSessionStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusChipWidget(
      label: switch (status) {
        ClaudeSessionStatus.busy => context.l10n.busy,
        ClaudeSessionStatus.waiting => context.l10n.waiting,
        ClaudeSessionStatus.idle => context.l10n.idle,
        ClaudeSessionStatus.unknown => context.l10n.unknown,
      },
      tone: switch (status) {
        ClaudeSessionStatus.busy => StatusTone.positive,
        ClaudeSessionStatus.waiting => StatusTone.warning,
        ClaudeSessionStatus.idle => StatusTone.neutral,
        ClaudeSessionStatus.unknown => StatusTone.neutral,
      },
    );
  }
}
