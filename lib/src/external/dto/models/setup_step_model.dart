import '../../../domain/dto/entities/setup_step_entity.dart';

class SetupStepModel extends SetupStepEntity {
  const SetupStepModel({required super.command, super.workingDirectory});

  factory SetupStepModel.fromJson(Map<String, dynamic> json) {
    final command = json['command'];
    final workingDirectory = json['workingDirectory'];

    return SetupStepModel(
      command: command is String ? command : '',
      workingDirectory: workingDirectory is String ? workingDirectory : '',
    );
  }

  factory SetupStepModel.fromEntity(SetupStepEntity entity) => SetupStepModel(
    command: entity.command,
    workingDirectory: entity.workingDirectory,
  );

  Map<String, dynamic> toJson() => {
    'command': command,
    if (workingDirectory.isNotEmpty) 'workingDirectory': workingDirectory,
  };
}
