import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/rule_report_status_enum.dart';

class ProjectRuleStatusChip extends StatelessWidget {
  const ProjectRuleStatusChip({
    super.key,
    required this.status,
  });

  final RuleReportStatus? status;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (status) {
      null => (context.l10n.pending, StatusTone.neutral),
      RuleReportStatus.applied => (context.l10n.applied, StatusTone.positive),
      RuleReportStatus.alreadyCovered => (
        context.l10n.already_covered,
        StatusTone.positive,
      ),
      RuleReportStatus.notApplicable => (
        context.l10n.not_applicable,
        StatusTone.neutral,
      ),
      RuleReportStatus.failed => (context.l10n.failed, StatusTone.negative),
    };

    return StatusChipWidget(label: label, tone: tone);
  }
}
