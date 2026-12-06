import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/proposal_status_enum.dart';

class ProposalStatusChip extends StatelessWidget {
  const ProposalStatusChip({
    super.key,
    required this.status,
  });

  final ProposalStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusChipWidget(
      label: switch (status) {
        ProposalStatus.open => context.l10n.open,
        ProposalStatus.applied => context.l10n.applied,
        ProposalStatus.rejected => context.l10n.rejected,
      },
      tone: switch (status) {
        ProposalStatus.open => StatusTone.warning,
        ProposalStatus.applied => StatusTone.positive,
        ProposalStatus.rejected => StatusTone.neutral,
      },
    );
  }
}
