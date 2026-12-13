import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/enums/principle_status_enum.dart';

class PrincipleStatusField extends StatelessWidget {
  const PrincipleStatusField({
    super.key,
    required this.status,
    required this.onChanged,
  });

  final PrincipleStatusEnum status;
  final ValueSetter<PrincipleStatusEnum> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<PrincipleStatusEnum>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: PrincipleStatusEnum.active,
          icon: const Icon(Icons.lightbulb_outline),
          label: Text(context.l10n.active),
        ),
        ButtonSegment(
          value: PrincipleStatusEnum.inactive,
          icon: const Icon(Icons.science_outlined),
          label: Text(context.l10n.under_analysis),
        ),
      ],
      selected: {status},
      onSelectionChanged: (selected) => onChanged(selected.single),
    );
  }
}
