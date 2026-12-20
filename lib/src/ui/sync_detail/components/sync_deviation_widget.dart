import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/entities/sync_deviation_entity.dart';
import '../../../domain/dto/enums/deviation_severity_enum.dart';

class SyncDeviationWidget extends StatelessWidget {
  const SyncDeviationWidget({
    super.key,
    required this.deviation,
  });

  final SyncDeviationEntity deviation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        StatusChipWidget(
          label: switch (deviation.severity) {
            DeviationSeverityEnum.fine => context.l10n.fine,
            DeviationSeverityEnum.minor => context.l10n.minor,
            DeviationSeverityEnum.major => context.l10n.major,
          },
          tone: switch (deviation.severity) {
            DeviationSeverityEnum.fine => StatusToneEnum.positive,
            DeviationSeverityEnum.minor => StatusToneEnum.warning,
            DeviationSeverityEnum.major => StatusToneEnum.negative,
          },
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    deviation.title,
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (deviation.isFixed)
                    StatusChipWidget(
                      label: context.l10n.fixed,
                      tone: StatusToneEnum.positive,
                      icon: Icons.check,
                    ),
                ],
              ),
              if (deviation.rule.isNotEmpty)
                SelectableText(
                  deviation.rule,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              if (deviation.description.isNotEmpty)
                SelectableText(deviation.description),

              for (final example in deviation.examples)
                SelectableText(
                  example,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
