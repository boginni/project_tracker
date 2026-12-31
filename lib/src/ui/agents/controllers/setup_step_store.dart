import 'package:flutter/material.dart';

import '../../../domain/dto/entities/setup_step_entity.dart';

/// One step's row in the setup steps dialog.
class SetupStepStore extends ChangeNotifier {
  final commandController = TextEditingController();
  final folderController = TextEditingController();

  SetupStepEntity get step => SetupStepEntity(
    command: commandController.text.trim(),
    workingDirectory: folderController.text.trim(),
  );

  @override
  void dispose() {
    commandController.dispose();
    folderController.dispose();
    super.dispose();
  }
}
