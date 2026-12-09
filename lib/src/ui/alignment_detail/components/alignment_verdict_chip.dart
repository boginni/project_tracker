import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/alignment_result_entity.dart';
import '../../../domain/dto/enums/alignment_result_status_enum.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';

class AlignmentVerdictChip extends StatelessWidget {
  const AlignmentVerdictChip({super.key, required this.result});

  final AlignmentResultEntity? result;

  @override
  Widget build(BuildContext context) {
    final result = this.result;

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
