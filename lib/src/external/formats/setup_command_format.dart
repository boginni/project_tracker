import '../../domain/dto/entities/setup_step_entity.dart';

class SetupCommandFormat {
  const SetupCommandFormat();

  /// Joins [steps] so each runs in its folder and a failed one stops the rest.
  String commandOf(List<SetupStepEntity> steps) {
    return steps.map(_stepCommandOf).join(' && ');
  }

  String _stepCommandOf(SetupStepEntity step) {
    final folder = step.workingDirectory;

    return folder.isEmpty
        ? '(${step.command})'
        : '(cd ${_quoted(folder)} && ${step.command})';
  }

  String _quoted(String text) => "'${text.replaceAll("'", r"'\''")}'";
}
