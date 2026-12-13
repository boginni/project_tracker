import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/proposal_status_enum.dart';

class ProposalDetailStatusWidget extends StatelessWidget {
  const ProposalDetailStatusWidget({
    super.key,
    required this.status,
  });

  final ProposalStatusEnum status;

  @override
  Widget build(BuildContext context) {
    return StatusChipWidget(
      label: switch (status) {
        ProposalStatusEnum.draft => context.l10n.draft,
        ProposalStatusEnum.open => context.l10n.open,
        ProposalStatusEnum.applied => context.l10n.applied,
        ProposalStatusEnum.rejected => context.l10n.rejected,
      },
      tone: switch (status) {
        ProposalStatusEnum.draft => StatusToneEnum.neutral,
        ProposalStatusEnum.open => StatusToneEnum.warning,
        ProposalStatusEnum.applied => StatusToneEnum.positive,
        ProposalStatusEnum.rejected => StatusToneEnum.neutral,
      },
    );
  }
}
