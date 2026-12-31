import 'package:flutter/material.dart';

import '../../../domain/dto/entities/setup_step_entity.dart';
import 'setup_step_store.dart';

class SetupStepsEditorStore extends ChangeNotifier {
  List<SetupStepStore> _rows = const [];
  bool _isBusy = false;

  /// As they were loaded or last saved, to tell whether anything changed.
  List<SetupStepEntity> savedSteps = const [];

  List<SetupStepStore> get rows => _rows;

  set rows(List<SetupStepStore> rows) {
    _rows = rows;
    notifyListeners();
  }

  /// While the steps load or save.
  bool get isBusy => _isBusy;

  set isBusy(bool isBusy) {
    _isBusy = isBusy;
    notifyListeners();
  }

  /// The steps with a command, as typed now.
  List<SetupStepEntity> get editedSteps => [
    for (final row in _rows)
      if (row.step.command.isNotEmpty) row.step,
  ];

  bool get hasChanges {
    final edited = editedSteps;

    if (edited.length != savedSteps.length) {
      return true;
    }

    return edited.indexed.any((entry) {
      final (index, step) = entry;

      return step.isSameAs(savedSteps[index]) == false;
    });
  }

  /// Changes while any of the [rows] is typed in.
  Listenable get editsListenable => Listenable.merge([
    this,
    for (final row in _rows) ...[row.commandController, row.folderController],
  ]);

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }

    super.dispose();
  }
}
