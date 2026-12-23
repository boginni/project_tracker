import 'package:feature_program_logos/feature_program_logos.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/run_option_kind_enum.dart';

class RunOptionLogoWidget extends StatelessWidget {
  const RunOptionLogoWidget({super.key, required this.kind, this.size = 20});

  final RunOptionKindEnum kind;

  final double size;

  @override
  Widget build(BuildContext context) {
    if (kind == RunOptionKindEnum.group) {
      return Icon(Icons.playlist_play, size: size);
    }

    return ProgramLogoWidget(
      logoAsset: switch (kind) {
        RunOptionKindEnum.flutter => ProgramLogoAssets.flutterSvg,
        RunOptionKindEnum.dart => ProgramLogoAssets.dartSvg,
        RunOptionKindEnum.python => ProgramLogoAssets.pythonSvg,
        RunOptionKindEnum.shell ||
        RunOptionKindEnum.group => ProgramLogoAssets.bashSvg,
      },
      size: size,
      fallback: Icon(Icons.play_arrow, size: size),
    );
  }
}
