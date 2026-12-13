import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/alignment_verdict_enum.dart';

class PrincipleAlignmentWidget extends StatelessWidget {
  const PrincipleAlignmentWidget({super.key, required this.verdict});

  final AlignmentVerdictEnum verdict;

  @override
  Widget build(BuildContext context) {
    return switch (verdict) {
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
    };
  }
}
