import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/principle_importance_enum.dart';

class PrincipleImportanceWidget extends StatelessWidget {
  const PrincipleImportanceWidget({
    super.key,
    required this.importance,
    this.style,
  });

  final int importance;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final label = switch (PrincipleImportanceEnum.of(importance)) {
      PrincipleImportanceEnum.niceToHave => context.l10n.nice_to_have,
      PrincipleImportanceEnum.helpful => context.l10n.helpful,
      PrincipleImportanceEnum.important => context.l10n.important,
      PrincipleImportanceEnum.veryImportant => context.l10n.very_important,
      PrincipleImportanceEnum.essential => context.l10n.essential,
    };

    return Text(context.l10n.x_percent_y(importance, label), style: style);
  }
}
