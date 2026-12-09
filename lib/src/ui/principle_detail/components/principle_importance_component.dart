import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/principle_importance_enum.dart';

class PrincipleImportanceComponent extends StatelessWidget {
  const PrincipleImportanceComponent({
    super.key,
    required this.importance,
    required this.isSaving,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final double importance;
  final bool isSaving;
  final ValueSetter<double> onChanged;
  final ValueSetter<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = importance.round();
    final label = switch (PrincipleImportanceEnum.of(percent)) {
      PrincipleImportanceEnum.niceToHave => context.l10n.nice_to_have,
      PrincipleImportanceEnum.helpful => context.l10n.helpful,
      PrincipleImportanceEnum.important => context.l10n.important,
      PrincipleImportanceEnum.veryImportant => context.l10n.very_important,
      PrincipleImportanceEnum.essential => context.l10n.essential,
    };

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.how_much_this_principle_matters,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  context.l10n.x_percent_y(percent, label),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: importance.clamp(0, 100),
              max: 100,
              divisions: 20,
              label: '$percent%',
              onChanged: isSaving ? null : onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ],
        ),
      ),
    );
  }
}
