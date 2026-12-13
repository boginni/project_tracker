import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class AlignmentVerdictCountWidget extends StatelessWidget {
  const AlignmentVerdictCountWidget({
    super.key,
    required this.count,
    required this.label,
    required this.tone,
  });

  final int count;
  final String label;
  final StatusToneEnum tone;

  @override
  Widget build(BuildContext context) {
    return StatusChipWidget(
      label: '$count $label',
      tone: count == 0 ? StatusToneEnum.neutral : tone,
    );
  }
}
