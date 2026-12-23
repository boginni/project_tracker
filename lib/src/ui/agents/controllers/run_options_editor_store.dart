import 'package:flutter/material.dart';

import '../../../domain/dto/entities/run_option_entity.dart';
import '../../../domain/dto/entities/run_option_files_entity.dart';

/// The run options dialog: the options being edited, the chosen one, and its fields.
class RunOptionsEditorStore extends ChangeNotifier {
  List<RunOptionEntity> _options = const [];
  int _selectedIndex = -1;
  RunOptionFilesEntity _files = const RunOptionFilesEntity();
  bool _isSaving = false;

  /// As saved in the project, to tell whether anything changed.
  List<RunOptionEntity> savedOptions = const [];

  final nameController = TextEditingController();

  final workingDirectoryController = TextEditingController();

  final entryPointController = TextEditingController();

  final envFileController = TextEditingController();

  final argumentsController = TextEditingController();

  final commandController = TextEditingController();

  /// Edited, not saved yet.
  List<RunOptionEntity> get options => _options;

  set options(List<RunOptionEntity> options) {
    _options = options;
    notifyListeners();
  }

  /// -1 when none is chosen.
  int get selectedIndex => _selectedIndex;

  set selectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  RunOptionEntity? get selectedOption {
    final isInRange = _selectedIndex >= 0 && _selectedIndex < _options.length;

    return isInRange ? _options[_selectedIndex] : null;
  }

  RunOptionFilesEntity get files => _files;

  set files(RunOptionFilesEntity files) {
    _files = files;
    notifyListeners();
  }

  /// Changes when the options or any field does, while it is typed.
  Listenable get editsListenable => Listenable.merge([
    this,
    nameController,
    workingDirectoryController,
    entryPointController,
    envFileController,
    argumentsController,
    commandController,
  ]);

  /// The options with the chosen one as its fields say now.
  List<RunOptionEntity> get editedOptions {
    final option = selectedOption;

    if (option == null) {
      return _options;
    }

    final name = nameController.text.trim();
    final edited = RunOptionEntity(
      name: name.isEmpty ? option.name : name,
      kind: option.kind,
      workingDirectory: workingDirectoryController.text.trim(),
      entryPoint: entryPointController.text.trim(),
      envFile: envFileController.text.trim(),
      arguments: argumentsController.text.trim(),
      command: commandController.text.trim(),
      members: option.members,
    );

    return [
      for (final (index, saved) in _options.indexed)
        index == _selectedIndex ? edited : saved,
    ];
  }

  bool get hasChanges {
    final edited = editedOptions;

    if (edited.length != savedOptions.length) {
      return true;
    }

    for (final (index, option) in edited.indexed) {
      if (_isSame(option, savedOptions[index]) == false) {
        return true;
      }
    }

    return false;
  }

  static bool _isSame(RunOptionEntity option, RunOptionEntity otherOption) =>
      option.name == otherOption.name &&
      option.kind == otherOption.kind &&
      option.workingDirectory == otherOption.workingDirectory &&
      option.entryPoint == otherOption.entryPoint &&
      option.envFile == otherOption.envFile &&
      option.arguments == otherOption.arguments &&
      option.command == otherOption.command &&
      option.members.join('\n') == otherOption.members.join('\n');

  bool get isSaving => _isSaving;

  set isSaving(bool isSaving) {
    _isSaving = isSaving;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    workingDirectoryController.dispose();
    entryPointController.dispose();
    envFileController.dispose();
    argumentsController.dispose();
    commandController.dispose();
    super.dispose();
  }
}
