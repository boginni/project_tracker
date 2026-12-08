import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/rule_report_status_enum.dart';

class ProjectRuleStatusChip extends StatelessWidget {
  const ProjectRuleStatusChip({
    super.key,
    required this.status,
  });

  final RuleReportStatusEnum? status;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (status) {
      null => (context.l10n.pending, StatusToneEnum.neutral),
      RuleReportStatusEnum.applied => (
        context.l10n.applied,
        StatusToneEnum.positive,
      ),
      RuleReportStatusEnum.alreadyCovered => (
        context.l10n.already_covered,
        StatusToneEnum.positive,
      ),
      RuleReportStatusEnum.notApplicable => (
        context.l10n.not_applicable,
        StatusToneEnum.neutral,
      ),
      RuleReportStatusEnum.failed => (
        context.l10n.failed,
        StatusToneEnum.negative,
      ),
    };

    return StatusChipWidget(label: label, tone: tone);
  }
}
