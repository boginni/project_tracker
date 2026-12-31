class SetupStepEntity {
  const SetupStepEntity({required this.command, this.workingDirectory = ''});

  final String command;

  /// From the project's folder; empty for the project's folder itself.
  final String workingDirectory;

  bool isSameAs(SetupStepEntity otherStep) =>
      command == otherStep.command &&
      workingDirectory == otherStep.workingDirectory;
}
