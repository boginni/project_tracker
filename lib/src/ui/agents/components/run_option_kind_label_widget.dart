import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/run_option_kind_enum.dart';

/// A run option kind's name, as the list and the Add menu show it.
class RunOptionKindLabelWidget extends StatelessWidget {
  const RunOptionKindLabelWidget({super.key, required this.kind, this.style});

  final RunOptionKindEnum kind;

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Text(
      switch (kind) {
        RunOptionKindEnum.flutter => l10n.flutter,
        RunOptionKindEnum.dart => l10n.dart,
        RunOptionKindEnum.python => l10n.python,
        RunOptionKindEnum.shell => l10n.shell_command,
        RunOptionKindEnum.group => l10n.group,
      },
      style: style,
    );
  }
}
