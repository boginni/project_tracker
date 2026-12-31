import '../../../domain/dto/entities/setup_step_entity.dart';
import '../../../domain/repositories/project_setup_repository.dart';
import 'open_project_store.dart';
import 'setup_step_store.dart';
import 'setup_steps_editor_store.dart';

class SetupStepsEditorController {
  const SetupStepsEditorController(this.repository, {required this.card});

  final ProjectSetupRepository repository;
  final OpenProjectStore card;

  SetupStepsEditorStore get store => card.setupStepsEditor;

  /// Loads the steps, unless unsaved ones were left from the last time.
  Future<void> open() async {
    if (store.hasChanges) {
      return;
    }

    store.isBusy = true;

    final result = await repository.getSteps(card.project.name);

    store.isBusy = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.savedSteps = result.success;
    _show(result.success);
  }

  void add() {
    store.rows = [...store.rows, SetupStepStore()];
  }

  void remove(SetupStepStore row) {
    store.rows = [...store.rows]..remove(row);
    row.dispose();
  }

  /// Moves a step to [newIndex], counted after it is taken out.
  void reorder(int oldIndex, int newIndex) {
    final rows = [...store.rows];
    final moved = rows.removeAt(oldIndex);

    store.rows = rows..insert(newIndex, moved);
  }

  /// Puts the default steps in place of the ones shown, not saved yet.
  Future<void> useDefaults() async {
    store.isBusy = true;

    final result = await repository.getDefaultSteps(card.project.name);

    store.isBusy = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    _show(result.success);
  }

  Future<void> save() async {
    final steps = store.editedSteps;

    store.isBusy = true;

    final result = await repository.setSteps(card.project.name, steps);

    if (result.isSuccess) {
      store.savedSteps = steps;
    }

    store.isBusy = false;

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  void _show(List<SetupStepEntity> steps) {
    final oldRows = store.rows;

    store.rows = [
      for (final step in steps)
        SetupStepStore()
          ..commandController.text = step.command
          ..folderController.text = step.workingDirectory,
    ];

    for (final row in oldRows) {
      row.dispose();
    }
  }
}
