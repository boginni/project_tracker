import '../../../domain/dto/entities/run_option_entity.dart';
import '../../../domain/dto/enums/run_option_kind_enum.dart';
import '../../../domain/repositories/project_run_repository.dart';
import 'open_project_store.dart';
import 'run_options_editor_store.dart';

/// Adds, edits and deletes a project's run options in its dialog, saved all at once.
class RunOptionsEditorController {
  const RunOptionsEditorController(this.runRepository, {required this.card});

  final ProjectRunRepository runRepository;

  final OpenProjectStore card;

  RunOptionsEditorStore get store => card.runOptionsEditor;

  /// Unsaved edits are kept from the last time it was open.
  Future<void> open() async {
    if (store.hasChanges == false) {
      store
        ..savedOptions = [...?card.runOptions]
        ..options = [...?card.runOptions];
      _show(store.options.isEmpty ? -1 : 0);
    }

    final filesResult = await runRepository.getRunOptionFiles(
      card.project.name,
    );

    if (filesResult.isFailure) {
      filesResult.failure.throwError();
    }

    store.files = filesResult.success;
  }

  void select(int index) {
    _keepEdits();
    _show(index);
  }

  /// [defaultName] is the kind's label, numbered when the project has one already.
  void add(RunOptionKindEnum kind, {required String defaultName}) {
    _keepEdits();

    final files = store.files;
    final takenNames = {for (final option in store.options) option.name};
    var name = defaultName;

    for (var number = 2; takenNames.contains(name); number++) {
      name = '$defaultName $number';
    }

    final folder = kind == RunOptionKindEnum.flutter ? 'lib/' : 'bin/';
    final mainFile = '${folder}main.dart';
    final dartEntryPoint = files.dartFiles.contains(mainFile)
        ? mainFile
        : files.dartFiles.where((file) => file.startsWith(folder)).firstOrNull;
    final option = RunOptionEntity(
      name: name,
      kind: kind,
      entryPoint: switch (kind) {
        RunOptionKindEnum.flutter ||
        RunOptionKindEnum.dart => dartEntryPoint ?? '',
        RunOptionKindEnum.python => files.pythonFiles.firstOrNull ?? '',
        RunOptionKindEnum.shell || RunOptionKindEnum.group => '',
      },
      envFile:
          kind == RunOptionKindEnum.shell || kind == RunOptionKindEnum.group
          ? ''
          : files.envFiles.where((file) => file == '.env').firstOrNull ?? '',
    );

    store.options = [...store.options, option];
    _show(store.options.length - 1);
  }

  /// Moves an option within its section (groups or individual runs) to
  /// [newIndex], counted after it is taken out; the list keeps the groups first.
  void reorder({
    required bool isGroup,
    required int oldIndex,
    required int newIndex,
  }) {
    _keepEdits();

    final selected = store.selectedOption;
    final groups = [...store.options.where((option) => option.isGroup)];
    final singles = [
      ...store.options.where((option) => option.isGroup == false),
    ];
    final section = isGroup ? groups : singles;

    if (oldIndex < 0 || oldIndex >= section.length) return;

    final moved = section.removeAt(oldIndex);

    section.insert(newIndex.clamp(0, section.length), moved);
    store.options = [...groups, ...singles];
    _show(selected == null ? -1 : store.options.indexOf(selected));
  }

  /// Puts a copy right after the option at [index] and opens it.
  void duplicate(int index, {required String copyName}) {
    _keepEdits();

    final source = store.options.elementAtOrNull(index);

    if (source == null) return;

    final takenNames = {for (final option in store.options) option.name};
    var name = copyName;

    for (var number = 2; takenNames.contains(name); number++) {
      name = '$copyName $number';
    }

    final copy = RunOptionEntity(
      name: name,
      kind: source.kind,
      workingDirectory: source.workingDirectory,
      entryPoint: source.entryPoint,
      envFile: source.envFile,
      arguments: source.arguments,
      command: source.command,
      members: source.members,
    );

    store.options = [...store.options]..insert(index + 1, copy);
    _show(index + 1);
  }

  void deleteSelected() {
    final index = store.selectedIndex;

    if (store.selectedOption == null) {
      return;
    }

    store.options = [...store.options]..removeAt(index);
    _show(index < store.options.length ? index : store.options.length - 1);
  }

  /// The entry point picked also moves the working directory to the package holding it.
  Future<void> pickEntryPoint() async {
    final kind = store.selectedOption?.kind;

    if (kind == null) return;

    final result = await runRepository.pickEntryPoint(
      card.project.name,
      kind,
      workingDirectory: store.workingDirectoryController.text.trim(),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    if (result.success case final entryPoint?) {
      store.entryPointController.text = entryPoint.entryPoint;
      store.workingDirectoryController.text = entryPoint.workingDirectory;
    }
  }

  Future<void> pickEnvFile() async {
    final result = await runRepository.pickProjectFile(
      card.project.name,
      workingDirectory: store.workingDirectoryController.text.trim(),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    if (result.success case final path?) {
      store.envFileController.text = path;
    }
  }

  Future<void> pickWorkingDirectory() async {
    final result = await runRepository.pickProjectFolder(
      card.project.name,
      workingDirectory: store.workingDirectoryController.text.trim(),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }

    if (result.success case final path?) {
      store.workingDirectoryController.text = path;
    }
  }

  Future<void> save() async {
    _keepEdits();
    store.isSaving = true;

    final saveResult = await runRepository.setRunOptions(
      card.project.name,
      store.options,
    );

    store.isSaving = false;

    if (saveResult.isFailure) {
      saveResult.failure.throwError();
    }

    card.runOptions = store.options;
    store.savedOptions = store.options;
  }

  void toggleMember(String name) {
    _keepEdits();

    final option = store.selectedOption;

    if (option == null || option.isGroup == false) {
      return;
    }

    final members = option.members.contains(name)
        ? [...option.members.where((member) => member != name)]
        : [...option.members, name];

    store.options = [
      for (final (index, saved) in store.options.indexed)
        index == store.selectedIndex
            ? RunOptionEntity(
                name: saved.name,
                kind: saved.kind,
                members: members,
              )
            : saved,
    ];
  }

  /// A renamed option keeps its place in the groups that run it.
  void _keepEdits() {
    final oldName = store.selectedOption?.name;
    final edited = store.editedOptions;
    final newName = store.selectedIndex < 0
        ? null
        : edited.elementAtOrNull(store.selectedIndex)?.name;
    final isRenamed = oldName != null && newName != null && oldName != newName;

    store.options = isRenamed
        ? [
            for (final option in edited)
              option.isGroup && option.members.contains(oldName)
                  ? RunOptionEntity(
                      name: option.name,
                      kind: option.kind,
                      members: [
                        for (final member in option.members)
                          member == oldName ? newName : member,
                      ],
                    )
                  : option,
          ]
        : edited;
  }

  void _show(int index) {
    store.selectedIndex = index;

    final option = store.selectedOption;

    store.nameController.text = option?.name ?? '';
    store.workingDirectoryController.text = option?.workingDirectory ?? '';
    store.entryPointController.text = option?.entryPoint ?? '';
    store.envFileController.text = option?.envFile ?? '';
    store.argumentsController.text = option?.arguments ?? '';
    store.commandController.text = option?.command ?? '';
  }
}
